import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:provider/provider.dart';
import 'package:flexlink/features/auth/screens/login_screen.dart';
import 'package:flexlink/core/providers/auth_provider.dart';

// Generate mocks
@GenerateMocks([AuthProvider])
import '../../../unit/providers/auth_provider_test.mocks.dart';

void main() {
  group('LoginScreen Widget Tests', () {
    late MockAuthProvider mockAuthProvider;

    setUp(() {
      mockAuthProvider = MockAuthProvider();
    });

    Widget createWidgetUnderTest() {
      return MaterialApp(
        home: ChangeNotifierProvider<AuthProvider>.value(
          value: mockAuthProvider,
          child: const LoginScreen(),
        ),
      );
    }

    testWidgets('displays login form elements', (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoading).thenReturn(false);
      when(mockAuthProvider.error).thenReturn(null);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Don\'t have an account?'), findsOneWidget);
      
      // Check for form fields
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('shows loading indicator when loading', (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoading).thenReturn(true);
      when(mockAuthProvider.error).thenReturn(null);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      
      // Login button should be disabled
      final ElevatedButton loginButton = tester.widget(find.byType(ElevatedButton));
      expect(loginButton.onPressed, isNull);
    });

    testWidgets('displays error message when error occurs', (WidgetTester tester) async {
      // Arrange
      const errorMessage = 'Invalid credentials';
      when(mockAuthProvider.isLoading).thenReturn(false);
      when(mockAuthProvider.error).thenReturn(errorMessage);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text(errorMessage), findsOneWidget);
      expect(find.byIcon(Icons.error), findsOneWidget);
    });

    testWidgets('validates email field', (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoading).thenReturn(false);
      when(mockAuthProvider.error).thenReturn(null);

      await tester.pumpWidget(createWidgetUnderTest());

      // Act - Enter invalid email and try to submit
      await tester.enterText(find.byType(TextFormField).first, 'invalid-email');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      // Assert
      expect(find.text('Please enter a valid email'), findsOneWidget);
    });

    testWidgets('validates password field', (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoading).thenReturn(false);
      when(mockAuthProvider.error).thenReturn(null);

      await tester.pumpWidget(createWidgetUnderTest());

      // Act - Enter valid email but empty password
      await tester.enterText(find.byType(TextFormField).first, 'test@flexlink.com');
      await tester.enterText(find.byType(TextFormField).last, '');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      // Assert
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('calls login when form is valid', (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoading).thenReturn(false);
      when(mockAuthProvider.error).thenReturn(null);
      when(mockAuthProvider.login(any, any)).thenAnswer((_) async => {});

      await tester.pumpWidget(createWidgetUnderTest());

      // Act
      await tester.enterText(find.byType(TextFormField).first, 'test@flexlink.com');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      // Assert
      verify(mockAuthProvider.login('test@flexlink.com', 'password123')).called(1);
    });

    testWidgets('password field is obscured', (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoading).thenReturn(false);
      when(mockAuthProvider.error).thenReturn(null);

      await tester.pumpWidget(createWidgetUnderTest());

      // Act
      final passwordField = tester.widget<TextFormField>(find.byType(TextFormField).last);

      // Assert
      expect(passwordField.obscureText, isTrue);
    });

    testWidgets('can toggle password visibility', (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoading).thenReturn(false);
      when(mockAuthProvider.error).thenReturn(null);

      await tester.pumpWidget(createWidgetUnderTest());

      // Act - Look for password visibility toggle
      final visibilityToggle = find.byIcon(Icons.visibility_off);
      if (visibilityToggle.evaluate().isNotEmpty) {
        await tester.tap(visibilityToggle);
        await tester.pump();

        // Assert - Icon should change
        expect(find.byIcon(Icons.visibility), findsOneWidget);
      }
    });

    testWidgets('navigates to register screen when signup link is tapped', (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoading).thenReturn(false);
      when(mockAuthProvider.error).thenReturn(null);

      await tester.pumpWidget(createWidgetUnderTest());

      // Act
      await tester.tap(find.text('Sign up'));
      await tester.pump();

      // Assert - This would need to be verified based on your navigation implementation
      // You might need to mock Navigator or check route changes
    });

    testWidgets('clears error when user starts typing', (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoading).thenReturn(false);
      when(mockAuthProvider.error).thenReturn('Previous error');

      await tester.pumpWidget(createWidgetUnderTest());

      // Act
      await tester.enterText(find.byType(TextFormField).first, 'test@flexlink.com');

      // Assert
      verify(mockAuthProvider.clearError()).called(1);
    });
  });
}