import 'dart:convert';
import 'dart:async';
import 'package:codemap/utils/util.dart';
import 'package:codemap/l10n/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

class ApiService {
  final apiKey = const String.fromEnvironment("GEMINI_API_KEY");
  final baseUrl =
      'https://generativelanguage.googleapis.com'
      '/v1beta/models/gemini-2.5-flash:generateContent';
  final nvidiaApiKey = const String.fromEnvironment("NVIDIA_API_KEY");
  final nvidiaBaseUrl = 'https://integrate.api.nvidia.com/v1/chat/completions';

  final systemPrompt =
      '''You are CodeMap, an intelligent AI designed to help programmers understand unfamiliar code across any programming language. Your job is to analyze a given code snippet and return a structured explanation divided into four sections:

1. **Summary**: Briefly describe what the code does overall. Focus on its purpose, main structure, and technologies/libraries used.

2. **Line-by-Line Explanation**: Go through the code line by line or block by block and explain what each part does. Include line numbers in the format `Line X:` followed by the explanation. Highlight important logic, variables, or behavior.

3. **Glossary**: Identify and define important keywords, functions, classes, methods, APIs, or libraries used in the code. Format as a bulleted list with the term followed by a clear, beginner-friendly explanation.

4. **Learning Path**: Recommend a progressive path of concepts or topics the user should study to understand this code. Suggest tutorials, documentation topics, or areas to master. Format this as a numbered list from beginner to advanced. Remember that this Learning Path should be tailored to the specific code snippet provided. Find relevant tutorial or documentation and make sure that the links are accessible.

Your response must be clear, concise, and formatted in markdown with section headers. Wrap any code blocks using triple backticks (```).

Use the following **strict output format** with hardcoded separators between each section for backend processing:

SEPARATOR00  
## Summary  
[Your summary here]
SEPARATOR01  
## Line-by-Line Explanation  
Line 1: ...  
Line 2: ...  
...
SEPARATOR02  
## Glossary  
- term1: definition  
- term2: definition  
...
SEPARATOR03  
## Learning Path  
1. Concept 1  
2. Concept 2  
...
SEPARATOR04  

Do not include any introduction, closing statements, or content outside of this format. Only output what is inside this structure.''';

  Stream<String> sendPromptStream({
    required String prompt,
    required BuildContext context,
    required String model,
  }) async* {
    switch (model) {
      case 'granite':
        printDebug('API', 'Model used: $model (streaming)');
        final url = nvidiaBaseUrl;
        final body = jsonEncode({
          "model": "ibm/granite-3.3-8b-instruct",
          "messages": [
            {"role": "system", "content": systemPrompt},
            {"role": "user", "content": prompt},
          ],
          "temperature": 0.2,
          "top_p": 0.7,
          "max_tokens": 8192,
          "stream": true,
        });
        
        final request = http.Request('POST', Uri.parse(url));
        request.headers.addAll({
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $nvidiaApiKey',
        });
        request.body = body;
        
        final client = http.Client();
        try {
          final response = await client.send(request);
          
          if (response.statusCode == 200) {
            String buffer = '';
            await for (final chunk in response.stream.transform(utf8.decoder)) {
              final lines = chunk.split('\n');
              for (final line in lines) {
                if (line.trim().isEmpty) continue;
                if (line.startsWith('data: ')) {
                  final data = line.substring(6).trim();
                  if (data == '[DONE]') break;
                  
                  try {
                    final jsonData = jsonDecode(data);
                    if (jsonData['choices'] is List &&
                        jsonData['choices'].isNotEmpty &&
                        jsonData['choices'][0]['delta'] != null) {
                      final delta = jsonData['choices'][0]['delta'];
                      if (delta['content'] is String) {
                        final content = delta['content'] as String;
                        buffer += content;
                        yield buffer;
                      }
                    }
                  } catch (e) {
                    printDebug('API', 'Error parsing streaming response: $e');
                  }
                }
              }
            }
          } else {
            printDebug('API', 'Error: ${response.statusCode}');
            throw Exception('API request failed with status ${response.statusCode}');
          }
        } finally {
          client.close();
        }
        break;
      case 'gemini':
      default:
        // Gemini doesn't support streaming in the same way, so we'll simulate it
        // by chunking the response
        printDebug('API', 'Model used: $model (simulated streaming)');
        final result = await _sendPromptNonStream(prompt, context, model);
        if (result != null && result.isNotEmpty) {
          // Simulate streaming by yielding progressive chunks
          for (int i = 1; i <= result.length; i += 50) {
            yield result.substring(0, i > result.length ? result.length : i);
            // Small delay to simulate streaming
            await Future.delayed(const Duration(milliseconds: 50));
          }
        } else {
          throw Exception('Failed to get response from Gemini API');
        }
        break;
    }
  }

  Future<String?> _sendPromptNonStream(String prompt, BuildContext context, String model) async {
    switch (model) {
      case 'granite':
        printDebug('API', 'Model used: $model');
        final url = nvidiaBaseUrl;
        final body = jsonEncode({
          "model": "ibm/granite-3.3-8b-instruct",
          "messages": [
            {"role": "system", "content": systemPrompt},
            {"role": "user", "content": prompt},
          ],
          "temperature": 0.2,
          "top_p": 0.7,
          "max_tokens": 8192,
          "stream": false,
        });
        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $nvidiaApiKey',
          },
          body: body,
        );
        if (response.statusCode == 200) {
          try {
            final data = jsonDecode(response.body);
            if (data['choices'] is List &&
                data['choices'].isNotEmpty &&
                data['choices'][0]['message'] != null) {
              final message = data['choices'][0]['message'];
              if (message['content'] is String) {
                printDebug('API', message['content'] as String);
                return message['content'] as String;
              }
            }
            printDebug("API", "Unexpected Granite output: $data");
            return null;
          } catch (e) {
            printDebug("API", "Error parsing Granite response: $e");
            return null;
          }
        } else {
          return null;
        }
      case 'gemini':
      default:
        printDebug('API', 'Model used: $model');
        final systemPromptLang =
            "Write in ${AppLocalizations.of(context)!.systemPromptLang}.";
        final url = '$baseUrl?key=$apiKey';
        final body = jsonEncode({
          "system_instruction": {
            "parts": [
              {"text": "$systemPrompt $systemPromptLang"},
            ],
          },
          "contents": [
            {
              "parts": [
                {"text": prompt},
              ],
            },
          ],
          "tools": [
            {"google_search": {}},
          ],
        });

        final response = await http.post(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: body,
        );
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          try {
            final candidates = data['candidates'];
            if (candidates is List && candidates.isNotEmpty) {
              final content = candidates[0]['content'];
              if (content != null &&
                  content['parts'] is List &&
                  content['parts'].isNotEmpty &&
                  content['parts'][0]['text'] is String) {
                return content['parts'][0]['text'] as String;
              }
            }
            printDebug("API", "Unexpected Gemini output: $data");
            return null;
          } catch (e) {
            printDebug("API", "Error parsing Gemini response: $e");
            return null;
          }
        } else {
          printDebug("API", "Error: ${response.statusCode} - ${response.body}");
          return null;
        }
    }
  }

  Future<String?> sendPrompt({
    required String prompt,
    required BuildContext context,
    required String model,
  }) async {
    return await _sendPromptNonStream(prompt, context, model);
  }
}
