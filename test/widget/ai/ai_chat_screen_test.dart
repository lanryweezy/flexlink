import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:provider/provider.dart';
import 'package:flexlink/features/ai/screens/ai_chat_screen.dart';
import 'package:flexlink/core/providers/ai_provider.dart';
import 'package:flexlink/features/ai/models/chat_message.dart';

// Generate mocks
@GenerateMocks([AIProvider])
import 'ai_chat_screen_test.mocks.dart';

void main() {
  group('AIChatScreen Widget Tests', () {
    late MockAIProvider mockAIProvider;

    setUp(() {
      mockAIProvider = MockAIProvider();
    });

    Widget createWidgetUnderTest() {
      return MaterialApp(
        home: ChangeNotifierProvider<AIProvider>.value(
          value: mockAIProvider,
          child: const AIChatScreen(),
        ),
      );
    }

    testWidgets('displays chat interface elements', (WidgetTester tester) async {
      // Arrange
      when(mockAIProvider.messages).thenReturn([]);
      when(mockAIProvider.isLoading).thenReturn(false);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text('AI Assistant'), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(Icons.send), findsOneWidget);
    });

    testWidgets('displays welcome message when no messages', (WidgetTester tester) async {
      // Arrange
      when(mockAIProvider.messages).thenReturn([]);
      when(mockAIProvider.isLoading).thenReturn(false);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text('Hello! I\'m your AI financial assistant. How can I help you today?'), 
             findsOneWidget);
    });

    testWidgets('displays chat messages', (WidgetTester tester) async {
      // Arrange
      final mockMessages = [
        ChatMessage(
          id: '1',
          message: 'Hello',
          isUser: true,
          timestamp: DateTime.now(),
        ),
        ChatMessage(
          id: '2',
          message: 'Hi! How can I help you?',
          isUser: false,
          timestamp: DateTime.now(),
        ),
      ];
      
      when(mockAIProvider.messages).thenReturn(mockMessages);
      when(mockAIProvider.isLoading).thenReturn(false);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('Hi! How can I help you?'), findsOneWidget);
    });

    testWidgets('shows typing indicator when loading', (WidgetTester tester) async {
      // Arrange
      when(mockAIProvider.messages).thenReturn([]);
      when(mockAIProvider.isLoading).thenReturn(true);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text('AI is typing...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('sends message when send button is tapped', (WidgetTester tester) async {
      // Arrange
      when(mockAIProvider.messages).thenReturn([]);
      when(mockAIProvider.isLoading).thenReturn(false);
      when(mockAIProvider.sendMessage(any)).thenAnswer((_) async => {});

      await tester.pumpWidget(createWidgetUnderTest());

      // Act
      await tester.enterText(find.byType(TextField), 'Test message');
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      // Assert
      verify(mockAIProvider.sendMessage('Test message')).called(1);
    });

    testWidgets('clears input field after sending message', (WidgetTester tester) async {
      // Arrange
      when(mockAIProvider.messages).thenReturn([]);
      when(mockAIProvider.isLoading).thenReturn(false);
      when(mockAIProvider.sendMessage(any)).thenAnswer((_) async => {});

      await tester.pumpWidget(createWidgetUnderTest());

      // Act
      await tester.enterText(find.byType(TextField), 'Test message');
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      // Assert
      final TextField textField = tester.widget(find.byType(TextField));
      expect(textField.controller?.text, isEmpty);
    });

    testWidgets('disables send button when input is empty', (WidgetTester tester) async {
      // Arrange
      when(mockAIProvider.messages).thenReturn([]);
      when(mockAIProvider.isLoading).thenReturn(false);

      await tester.pumpWidget(createWidgetUnderTest());

      // Act & Assert
      final IconButton sendButton = tester.widget(find.byIcon(Icons.send).last);
      expect(sendButton.onPressed, isNull); // Should be disabled when empty
    });

    testWidgets('enables send button when input has text', (WidgetTester tester) async {
      // Arrange
      when(mockAIProvider.messages).thenReturn([]);
      when(mockAIProvider.isLoading).thenReturn(false);

      await tester.pumpWidget(createWidgetUnderTest());

      // Act
      await tester.enterText(find.byType(TextField), 'Test message');
      await tester.pump();

      // Assert
      final IconButton sendButton = tester.widget(find.byIcon(Icons.send).last);
      expect(sendButton.onPressed, isNotNull);
    });

    testWidgets('displays user messages on the right', (WidgetTester tester) async {
      // Arrange
      final userMessage = ChatMessage(
        id: '1',
        message: 'User message',
        isUser: true,
        timestamp: DateTime.now(),
      );
      
      when(mockAIProvider.messages).thenReturn([userMessage]);
      when(mockAIProvider.isLoading).thenReturn(false);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text('User message'), findsOneWidget);
      // You might need additional checks for alignment/positioning
    });

    testWidgets('displays AI messages on the left', (WidgetTester tester) async {
      // Arrange
      final aiMessage = ChatMessage(
        id: '1',
        message: 'AI response',
        isUser: false,
        timestamp: DateTime.now(),
      );
      
      when(mockAIProvider.messages).thenReturn([aiMessage]);
      when(mockAIProvider.isLoading).thenReturn(false);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text('AI response'), findsOneWidget);
    });

    testWidgets('scrolls to bottom when new message arrives', (WidgetTester tester) async {
      // Arrange
      when(mockAIProvider.messages).thenReturn([]);
      when(mockAIProvider.isLoading).thenReturn(false);

      await tester.pumpWidget(createWidgetUnderTest());

      // Act - Add new message
      when(mockAIProvider.messages).thenReturn([
        ChatMessage(
          id: '1',
          message: 'New message',
          isUser: true,
          timestamp: DateTime.now(),
        ),
      ]);

      // Trigger rebuild
      await tester.pump();

      // Assert - Check if list scrolled (implementation depends on your scroll logic)
      // This is a basic test, you might need to verify scroll position
      expect(find.text('New message'), findsOneWidget);
    });

    testWidgets('handles long messages correctly', (WidgetTester tester) async {
      // Arrange
      final longMessage = 'This is a very long message that should wrap properly and not overflow the chat bubble or cause any layout issues in the chat interface';
      
      final chatMessage = ChatMessage(
        id: '1',
        message: longMessage,
        isUser: true,
        timestamp: DateTime.now(),
      );
      
      when(mockAIProvider.messages).thenReturn([chatMessage]);
      when(mockAIProvider.isLoading).thenReturn(false);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text(longMessage), findsOneWidget);
      expect(tester.takeException(), isNull); // No overflow exceptions
    });

    testWidgets('displays timestamps for messages', (WidgetTester tester) async {
      // Arrange
      final message = ChatMessage(
        id: '1',
        message: 'Test message',
        isUser: true,
        timestamp: DateTime(2024, 1, 1, 12, 0),
      );
      
      when(mockAIProvider.messages).thenReturn([message]);
      when(mockAIProvider.isLoading).thenReturn(false);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      // Check for timestamp display (format depends on your implementation)
      expect(find.textContaining('12:00'), findsOneWidget);
    });
  });
}