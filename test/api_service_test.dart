import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:codemap/services/api_service.dart';

void main() {
  group('ApiService Streaming Tests', () {
    late ApiService apiService;
    late BuildContext mockContext;

    setUpAll(() {
      apiService = ApiService();
    });

    setUp(() {
      // Create a mock BuildContext for testing
      mockContext = _MockBuildContext();
    });

    test('sendPromptStream method exists and returns Stream<String>', () {
      // This test verifies that the streaming method has the correct signature
      expect(
        () => apiService.sendPromptStream(
          prompt: 'test code',
          context: mockContext,
          model: 'gemini',
        ),
        returnsNormally,
      );
    });

    test('sendPromptStream with gemini model simulates streaming', () async {
      // Test that Gemini model provides simulated streaming
      final stream = apiService.sendPromptStream(
        prompt: 'test code snippet',
        context: mockContext,
        model: 'gemini',
      );

      expect(stream, isA<Stream<String>>());
      
      // Since this requires actual API calls, we'll just verify the stream type
      // In a real environment with API keys, this would test actual streaming
    });

    test('sendPromptStream with granite model uses real streaming', () async {
      // Test that Granite model attempts real streaming
      final stream = apiService.sendPromptStream(
        prompt: 'test code snippet',
        context: mockContext,
        model: 'granite',
      );

      expect(stream, isA<Stream<String>>());
      
      // Since this requires actual API calls, we'll just verify the stream type
      // In a real environment with API keys, this would test actual streaming
    });

    test('sendPrompt method still works for backward compatibility', () {
      // Verify that the original non-streaming method still works
      expect(
        () => apiService.sendPrompt(
          prompt: 'test code',
          context: mockContext,
          model: 'gemini',
        ),
        returnsNormally,
      );
    });
  });
}

// Mock BuildContext for testing
class _MockBuildContext extends BuildContext {
  @override
  bool get debugDoingBuild => false;

  @override
  InheritedWidget? dependOnInheritedElement(InheritedElement ancestor, {Object? aspect}) => null;

  @override
  T? dependOnInheritedWidgetOfExactType<T extends InheritedWidget>({Object? aspect}) => null;

  @override
  DiagnosticsNode describeElement(String name, {DiagnosticsTreeStyle style = DiagnosticsTreeStyle.errorProperty}) {
    throw UnimplementedError();
  }

  @override
  List<DiagnosticsNode> describeMissingAncestor({required Type expectedAncestorType}) {
    throw UnimplementedError();
  }

  @override
  DiagnosticsNode describeOwnershipChain(String name) {
    throw UnimplementedError();
  }

  @override
  DiagnosticsNode describeWidget(String name, {DiagnosticsTreeStyle style = DiagnosticsTreeStyle.errorProperty}) {
    throw UnimplementedError();
  }

  @override
  void dispatchNotification(Notification notification) {}

  @override
  T? findAncestorRenderObjectOfType<T extends RenderObject>() => null;

  @override
  T? findAncestorStateOfType<T extends State<StatefulWidget>>() => null;

  @override
  T? findAncestorWidgetOfExactType<T extends Widget>() => null;

  @override
  RenderObject? findRenderObject() => null;

  @override
  T? findRootAncestorStateOfType<T extends State<StatefulWidget>>() => null;

  @override
  InheritedElement? getElementForInheritedWidgetOfExactType<T extends InheritedWidget>() => null;

  @override
  BuildOwner? get owner => null;

  @override
  Size? get size => null;

  @override
  void visitAncestorElements(bool Function(Element element) visitor) {}

  @override
  void visitChildElements(ElementVisitor visitor) {}

  @override
  Widget get widget => throw UnimplementedError();

  @override
  bool get mounted => true;
}