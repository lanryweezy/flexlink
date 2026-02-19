import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:flexlink/core/providers/auth_provider.dart';
import 'package:flexlink/core/services/api_service.dart';
import 'package:flexlink/core/models/user_model.dart';

// Generate mocks
@GenerateMocks([ApiService])
import 'auth_provider_test.mocks.dart';

void main() {
  group('AuthProvider Tests', () {
    late AuthProvider authProvider;
    late MockApiService mockApiService;

    setUp(() {
      mockApiService = MockApiService();
      authProvider = AuthProvider();
      // Inject mock service (you may need to modify AuthProvider to accept injection)
    });

    group('Login', () {
      test('successful login updates state correctly', () async {
        // Arrange
        const email = 'test@flexlink.com';
        const password = 'password123';
        final mockUser = UserModel(
          id: '1',
          email: email,
          firstName: 'Test',
          lastName: 'User',
          phoneNumber: '08012345678',
        );
        
        when(mockApiService.login(email, password))
            .thenAnswer((_) async => {
              'user': mockUser.toJson(),
              'access_token': 'mock_token',
              'token_type': 'bearer'
            });

        // Act
        await authProvider.login(email, password);

        // Assert
        expect(authProvider.isAuthenticated, true);
        expect(authProvider.user, isNotNull);
        expect(authProvider.user?.email, email);
        expect(authProvider.isLoading, false);
        expect(authProvider.error, isNull);
      });

      test('failed login sets error state', () async {
        // Arrange
        const email = 'test@flexlink.com';
        const password = 'wrongpassword';
        
        when(mockApiService.login(email, password))
            .thenThrow(Exception('Invalid credentials'));

        // Act
        await authProvider.login(email, password);

        // Assert
        expect(authProvider.isAuthenticated, false);
        expect(authProvider.user, isNull);
        expect(authProvider.isLoading, false);
        expect(authProvider.error, isNotNull);
        expect(authProvider.error, contains('Invalid credentials'));
      });

      test('login sets loading state during request', () async {
        // Arrange
        const email = 'test@flexlink.com';
        const password = 'password123';
        
        when(mockApiService.login(email, password))
            .thenAnswer((_) async {
              // Simulate delay
              await Future.delayed(const Duration(milliseconds: 100));
              return {
                'user': {'id': '1', 'email': email},
                'access_token': 'token'
              };
            });

        // Act
        final loginFuture = authProvider.login(email, password);
        
        // Assert loading state
        expect(authProvider.isLoading, true);
        expect(authProvider.error, isNull);

        await loginFuture;
        
        expect(authProvider.isLoading, false);
      });
    });

    group('Registration', () {
      test('successful registration creates user', () async {
        // Arrange
        final registrationData = {
          'email': 'newuser@flexlink.com',
          'password': 'password123',
          'firstName': 'New',
          'lastName': 'User',
          'phoneNumber': '08087654321',
        };
        
        final mockUser = UserModel(
          id: '2',
          email: registrationData['email']!,
          firstName: registrationData['firstName']!,
          lastName: registrationData['lastName']!,
          phoneNumber: registrationData['phoneNumber']!,
        );

        when(mockApiService.register(registrationData))
            .thenAnswer((_) async => mockUser.toJson());

        // Act
        await authProvider.register(registrationData);

        // Assert
        expect(authProvider.error, isNull);
        expect(authProvider.isLoading, false);
      });

      test('registration with existing email fails', () async {
        // Arrange
        final registrationData = {
          'email': 'existing@flexlink.com',
          'password': 'password123',
          'firstName': 'Existing',
          'lastName': 'User',
          'phoneNumber': '08087654321',
        };

        when(mockApiService.register(registrationData))
            .thenThrow(Exception('Email already registered'));

        // Act
        await authProvider.register(registrationData);

        // Assert
        expect(authProvider.error, isNotNull);
        expect(authProvider.error, contains('already registered'));
        expect(authProvider.isLoading, false);
      });
    });

    group('Logout', () {
      test('logout clears user state', () async {
        // Arrange - set up authenticated state
        authProvider.setUser(UserModel(
          id: '1',
          email: 'test@flexlink.com',
          firstName: 'Test',
          lastName: 'User',
          phoneNumber: '08012345678',
        ));

        // Act
        await authProvider.logout();

        // Assert
        expect(authProvider.isAuthenticated, false);
        expect(authProvider.user, isNull);
        expect(authProvider.error, isNull);
      });
    });

    group('Token Management', () {
      test('valid token maintains authentication', () async {
        // Arrange
        when(mockApiService.validateToken('valid_token'))
            .thenAnswer((_) async => true);

        // Act
        await authProvider.checkAuthStatus();

        // Assert - would need to check if token is valid
        // This depends on your implementation
      });

      test('invalid token clears authentication', () async {
        // Arrange
        when(mockApiService.validateToken(any))
            .thenAnswer((_) async => false);

        // Act
        await authProvider.checkAuthStatus();

        // Assert
        expect(authProvider.isAuthenticated, false);
        expect(authProvider.user, isNull);
      });
    });

    group('State Management', () {
      test('notifies listeners on state change', () {
        // Arrange
        var notificationCount = 0;
        authProvider.addListener(() {
          notificationCount++;
        });

        // Act
        authProvider.setLoading(true);
        authProvider.setError('Test error');
        authProvider.clearError();

        // Assert
        expect(notificationCount, 3);
      });

      test('error state can be cleared', () {
        // Arrange
        authProvider.setError('Test error');
        expect(authProvider.error, 'Test error');

        // Act
        authProvider.clearError();

        // Assert
        expect(authProvider.error, isNull);
      });
    });
  });
}