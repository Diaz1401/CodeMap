import 'dart:async';

/// Demo class to demonstrate the streaming API behavior
/// This can be used for testing and development without API keys
class StreamingApiDemo {
  /// Simulates the streaming response behavior
  static Stream<String> demonstrateStreaming() async* {
    const response = '''SEPARATOR00
## Summary
This is a simple "Hello World" program written in Python. It demonstrates the most basic output operation in Python programming.

SEPARATOR01
## Line-by-Line Explanation
Line 1: The `print()` function is called with the string "Hello World" as an argument. This outputs the text to the console.

SEPARATOR02
## Glossary
- print(): A built-in Python function that outputs text to the console
- String: A sequence of characters enclosed in quotes

SEPARATOR03
## Learning Path
1. Learn Python syntax basics
2. Understand functions and built-in functions
3. Explore string manipulation
4. Study input/output operations

SEPARATOR04''';

    // Simulate streaming by yielding progressive chunks
    for (int i = 1; i <= response.length; i += 25) {
      final chunk = response.substring(0, i > response.length ? response.length : i);
      yield chunk;
      // Small delay to simulate network latency
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  /// Demonstrates how to listen to the stream
  static Future<void> demonstrateStreamUsage() async {
    print('=== Streaming API Demo ===\n');
    
    await for (final partialResponse in demonstrateStreaming()) {
      // Clear the console (works in some terminals)
      print('\x1B[2J\x1B[0;0H');
      print('Current response length: ${partialResponse.length} characters');
      print('Current content:');
      print('-' * 50);
      print(partialResponse);
      print('-' * 50);
      print('\nStreaming in progress...\n');
    }
    
    print('✅ Streaming complete!');
  }
}

/// Test function that can be run independently
void main() async {
  await StreamingApiDemo.demonstrateStreamUsage();
}