# Streaming AI Response Implementation

## Overview

This implementation adds streaming support to the CodeMap app, allowing users to see AI responses being generated in real-time instead of waiting for the entire response to complete.

## Key Changes

### 1. API Service (`lib/services/api_service.dart`)

#### New Streaming Method
- Added `sendPromptStream()` method that returns `Stream<String>`
- Supports both Granite/NVIDIA and Gemini APIs
- Real streaming for Granite API using Server-Sent Events (SSE)
- Simulated streaming for Gemini API by chunking the complete response

#### Implementation Details

**Granite/NVIDIA API Streaming:**
- Enables `"stream": true` in the API request
- Uses `http.Request` and `http.Client.send()` for streaming responses
- Parses Server-Sent Events format (`data: {...}`)
- Accumulates content from `delta.content` fields
- Yields progressive content updates

**Gemini API Streaming (Simulated):**
- Gets complete response using existing non-streaming method
- Chunks the response into smaller pieces (50 characters)
- Yields progressive chunks with small delays to simulate streaming
- Provides smooth user experience even without native streaming support

### 2. Results Page (`lib/pages/results_page.dart`)

#### Stream Integration
- Added `StreamSubscription<String>?` for managing the stream
- Updated `_fetchAiResult()` to use streaming API
- Listens to stream updates and updates UI in real-time
- Proper cleanup of stream subscriptions in `dispose()`

#### User Experience Improvements
- Content appears progressively as it's generated
- Maintains existing section parsing with separators
- Smooth updates without UI flickering
- Error handling for stream failures

## Technical Benefits

1. **Improved User Experience:**
   - No more waiting for complete responses
   - Real-time feedback shows progress
   - Reduces perceived response time

2. **Backward Compatibility:**
   - Original `sendPrompt()` method still available
   - Existing code continues to work unchanged
   - Gradual migration path

3. **Resource Efficiency:**
   - Streaming reduces memory usage for large responses
   - Better handling of network interruptions
   - Progressive rendering reduces UI blocking

## Testing

### Unit Tests
- `test/api_service_test.dart`: Tests streaming method signatures
- `test/results_page_test.dart`: Tests UI integration with streaming
- `test/streaming_demo.dart`: Demonstrates streaming behavior

### Manual Testing
Run the streaming demo:
```bash
dart test/streaming_demo.dart
```

## Usage Examples

### Basic Streaming Usage
```dart
final apiService = ApiService();
await for (final partialResponse in apiService.sendPromptStream(
  prompt: codeToAnalyze,
  context: context,
  model: 'granite',
)) {
  // Update UI with partialResponse
  setState(() {
    content = partialResponse;
  });
}
```

### With Error Handling
```dart
StreamSubscription<String>? subscription;

subscription = apiService.sendPromptStream(
  prompt: codeToAnalyze,
  context: context,
  model: 'granite',
).listen(
  (partialResponse) {
    setState(() => content = partialResponse);
  },
  onError: (error) {
    setState(() => errorMessage = 'Stream failed: $error');
  },
  onDone: () {
    setState(() => isComplete = true);
  },
);

// Don't forget to cancel when done
await subscription?.cancel();
```

## API Response Format

### Granite/NVIDIA Streaming Format
```
data: {"choices":[{"delta":{"content":"Hello"}}]}
data: {"choices":[{"delta":{"content":" World"}}]}
data: [DONE]
```

### Progressive Content Building
```
Iteration 1: "Hello"
Iteration 2: "Hello World"
Iteration 3: "Hello World\n\nThis is..."
```

## Error Handling

- Network failures throw exceptions caught by stream error handlers
- JSON parsing errors are logged but don't stop the stream
- API errors (non-200 responses) throw exceptions
- Stream subscriptions are properly cancelled on widget disposal

## Performance Considerations

- Chunking size (50 characters) balances smoothness vs. performance
- Stream delays (50ms) provide smooth visual updates
- Memory usage is reduced compared to buffering complete responses
- UI updates are throttled to avoid excessive rebuilds

## Future Improvements

1. **Adaptive Chunking:** Adjust chunk size based on response length
2. **Real Gemini Streaming:** Implement when Google adds streaming support
3. **Progress Indicators:** Show percentage completion
4. **Pause/Resume:** Allow users to pause streaming
5. **Caching:** Cache partial responses for better performance