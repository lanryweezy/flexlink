import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import '../constants/app_constants.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final Dio _dio = Dio();
  
  User? _user;
  String? _token;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _error;

  // Getters
  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get error => _error;

  AuthProvider() {
    _initializeDio();
    _loadStoredAuth();
  }

  void _initializeDio() {
    _dio.options.baseUrl = AppConstants.baseUrl;
    _dio.options.connectTimeout = AppConstants.requestTimeout;
    _dio.options.receiveTimeout = AppConstants.requestTimeout;
  }

  Future<void> _loadStoredAuth() async {
    try {
      final storedToken = await _storage.read(key: AppConstants.tokenKey);
      final storedUser = await _storage.read(key: AppConstants.userKey);
      
      if (storedToken != null && storedUser != null) {
        _token = storedToken;
        _user = User.fromJson(jsonDecode(storedUser) as Map<String, dynamic>);
        _isAuthenticated = true;
        _setupAuthInterceptor();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading stored auth: $e');
    }
  }

  void _setupAuthInterceptor() {
    _dio.interceptors.clear();
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_token != null) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            logout();
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();
    
    try {
      final response = await _dio.post(
        AppConstants.loginEndpoint,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        _token = data['access_token'];
        _user = User.fromJson(data['user']);
        _isAuthenticated = true;
        
        // Store auth data
        await _storage.write(key: AppConstants.tokenKey, value: _token);
        await _storage.write(key: AppConstants.userKey, value: data['user']);
        
        _setupAuthInterceptor();
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _handleDioError(e);
    } catch (e) {
      _setError('An unexpected error occurred');
    } finally {
      _setLoading(false);
    }
    
    return false;
  }

  Future<bool> register(String email, String password, String fullName, String phoneNumber) async {
    _setLoading(true);
    _clearError();
    
    try {
      final response = await _dio.post(
        AppConstants.registerEndpoint,
        data: {
          'email': email,
          'password': password,
          'full_name': fullName,
          'phone_number': phoneNumber,
        },
      );

      if (response.statusCode == 201) {
        final data = response.data;
        _token = data['access_token'];
        _user = User.fromJson(data['user']);
        _isAuthenticated = true;
        
        // Store auth data
        await _storage.write(key: AppConstants.tokenKey, value: _token);
        await _storage.write(key: AppConstants.userKey, value: data['user']);
        
        _setupAuthInterceptor();
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _handleDioError(e);
    } catch (e) {
      _setError('An unexpected error occurred');
    } finally {
      _setLoading(false);
    }
    
    return false;
  }

  Future<void> logout() async {
    _user = null;
    _token = null;
    _isAuthenticated = false;
    
    // Clear stored data
    await _storage.delete(key: AppConstants.tokenKey);
    await _storage.delete(key: AppConstants.userKey);
    
    // Clear interceptors
    _dio.interceptors.clear();
    
    notifyListeners();
  }

  Future<bool> updateProfile(String fullName, String phoneNumber) async {
    if (!_isAuthenticated) return false;
    
    _setLoading(true);
    _clearError();
    
    try {
      final response = await _dio.put(
        AppConstants.userProfileEndpoint,
        data: {
          'full_name': fullName,
          'phone_number': phoneNumber,
        },
      );

      if (response.statusCode == 200) {
        _user = User.fromJson(response.data);
        await _storage.write(key: AppConstants.userKey, value: response.data);
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _handleDioError(e);
    } catch (e) {
      _setError('An unexpected error occurred');
    } finally {
      _setLoading(false);
    }
    
    return false;
  }

  void _handleDioError(DioException e) {
    if (e.response?.statusCode == 401) {
      _setError(AppConstants.invalidCredentials);
    } else if (e.response?.statusCode == 422) {
      final errors = e.response?.data['detail'];
      if (errors is List) {
        _setError(errors.first.toString());
      } else {
        _setError('Invalid input data');
      }
    } else if (e.type == DioExceptionType.connectionTimeout ||
               e.type == DioExceptionType.receiveTimeout) {
      _setError('Request timeout. Please try again.');
    } else if (e.type == DioExceptionType.connectionError) {
      _setError(AppConstants.networkError);
    } else {
      _setError(AppConstants.serverError);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
} 