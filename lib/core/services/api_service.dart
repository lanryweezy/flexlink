import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/api_response.dart';
import '../utils/logger.dart';

class ApiService {
  late Dio _dio;
  String? _authToken;
  final Logger _logger = Logger();
  
  // Configuration
  static const String baseUrl = 'http://localhost:8000/api/v1'; // Change for production
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);
  
  ApiService() {
    _initializeDio();
  }
  
  void _initializeDio() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      sendTimeout: sendTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'User-Agent': 'Flexlink/1.0.0',
      },
    ));
    
    // Add interceptors
    _dio.interceptors.addAll([
      _LoggingInterceptor(_logger),
      _AuthInterceptor(),
      _RetryInterceptor(maxRetries: maxRetries, retryDelay: retryDelay),
      _ErrorInterceptor(_logger),
    ]);
  }
  
  // Set authentication token
  void setAuthToken(String token) {
    _authToken = token;
  }
  
  // Clear authentication token
  void clearAuthToken() {
    _authToken = null;
  }
  
  // GET request
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        cancelToken: cancelToken,
      );
      
      return ApiResponse.success(response.data as T);
    } on DioException catch (e) {
      return _handleDioError<T>(e);
    } catch (e) {
      return ApiResponse.error('Unexpected error: ${e.toString()}');
    }
  }
  
  // POST request
  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        cancelToken: cancelToken,
      );
      
      return ApiResponse.success(response.data as T);
    } on DioException catch (e) {
      return _handleDioError<T>(e);
    } catch (e) {
      return ApiResponse.error('Unexpected error: ${e.toString()}');
    }
  }
  
  // PUT request
  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        cancelToken: cancelToken,
      );
      
      return ApiResponse.success(response.data as T);
    } on DioException catch (e) {
      return _handleDioError<T>(e);
    } catch (e) {
      return ApiResponse.error('Unexpected error: ${e.toString()}');
    }
  }
  
  // DELETE request
  Future<ApiResponse<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        cancelToken: cancelToken,
      );
      
      return ApiResponse.success(response.data as T);
    } on DioException catch (e) {
      return _handleDioError<T>(e);
    } catch (e) {
      return ApiResponse.error('Unexpected error: ${e.toString()}');
    }
  }
  
  // PATCH request
  Future<ApiResponse<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        cancelToken: cancelToken,
      );
      
      return ApiResponse.success(response.data as T);
    } on DioException catch (e) {
      return _handleDioError<T>(e);
    } catch (e) {
      return ApiResponse.error('Unexpected error: ${e.toString()}');
    }
  }
  
  // Upload file
  Future<ApiResponse<T>> uploadFile<T>(
    String path, {
    required String filePath,
    String fieldName = 'file',
    Map<String, dynamic>? extraData,
    Map<String, String>? headers,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final formData = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath),
        ...?extraData,
      });
      
      final response = await _dio.post<T>(
        path,
        data: formData,
        options: Options(headers: headers),
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      );
      
      return ApiResponse.success(response.data as T);
    } on DioException catch (e) {
      return _handleDioError<T>(e);
    } catch (e) {
      return ApiResponse.error('File upload failed: ${e.toString()}');
    }
  }
  
  // Download file
  Future<ApiResponse<String>> downloadFile(
    String url, {
    required String savePath,
    Map<String, String>? headers,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.download(
        url,
        savePath,
        options: Options(headers: headers),
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
      );
      
      if (response.statusCode == 200) {
        return ApiResponse.success(savePath);
      } else {
        return ApiResponse.error('Download failed with status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      return _handleDioError<String>(e);
    } catch (e) {
      return ApiResponse.error('Download failed: ${e.toString()}');
    }
  }
  
  // Handle Dio errors
  ApiResponse<T> _handleDioError<T>(DioException e) {
    String message;
    
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'Connection timeout. Please check your internet connection.';
        break;
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final responseData = e.response?.data;
        
        if (statusCode == 401) {
          message = 'Authentication failed. Please login again.';
          // Trigger logout
          _handleAuthError();
        } else if (statusCode == 403) {
          message = 'Access denied. You don\'t have permission for this action.';
        } else if (statusCode == 404) {
          message = 'Service not found. Please try again later.';
        } else if (statusCode == 422) {
          final details = responseData?['details'] as List?;
          if (details != null && details.isNotEmpty) {
            message = details.first['message'] ?? 'Invalid input data.';
          } else {
            message = responseData?['message'] ?? 'Invalid input data.';
          }
        } else if (statusCode == 429) {
          message = 'Too many requests. Please wait a moment and try again.';
        } else if (statusCode == 500) {
          message = 'Server error. Please try again later.';
        } else {
          message = responseData?['message'] ?? 'Request failed with status $statusCode';
        }
        break;
      case DioExceptionType.cancel:
        message = 'Request cancelled.';
        break;
      case DioExceptionType.connectionError:
        message = 'No internet connection. Please check your network.';
        break;
      default:
        message = 'Network error occurred.';
    }
    
    _logger.error('API Error: $message', error: e);
    return ApiResponse.error(message);
  }
  
  // Handle authentication errors
  void _handleAuthError() {
    // Clear auth token
    clearAuthToken();
    
    // TODO: Navigate to login screen
    // This should be handled by the app's navigation system
    _logger.warning('Authentication error - user should be logged out');
  }
  
  // Cancel all requests
  void cancelAllRequests() {
    _dio.close();
  }
  
  // Get current auth token
  String? get authToken => _authToken;
}

// Logging Interceptor
class _LoggingInterceptor extends Interceptor {
  final Logger _logger;
  
  _LoggingInterceptor(this._logger);
  
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.info('API Request: ${options.method} ${options.path}');
    if (kDebugMode) {
      _logger.debug('Request Headers: ${options.headers}');
      _logger.debug('Request Data: ${options.data}');
    }
    handler.next(options);
  }
  
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.info('API Response: ${response.statusCode} ${response.requestOptions.path}');
    if (kDebugMode) {
      _logger.debug('Response Data: ${response.data}');
    }
    handler.next(response);
  }
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.error('API Error: ${err.message}', error: err);
    handler.next(err);
  }
}

// Authentication Interceptor
class _AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add auth token if available
    final token = options.headers['Authorization']?.toString();
    if (token != null && token.startsWith('Bearer ')) {
      // Token already present
    } else {
      // Add default auth token if available
      // This will be set by the ApiService
    }
    handler.next(options);
  }
}

// Retry Interceptor
class _RetryInterceptor extends Interceptor {
  final int maxRetries;
  final Duration retryDelay;
  
  _RetryInterceptor({
    required this.maxRetries,
    required this.retryDelay,
  });
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (_shouldRetry(err) && err.requestOptions.extra['retryCount'] == null) {
      err.requestOptions.extra['retryCount'] = 0;
    }
    
    final retryCount = err.requestOptions.extra['retryCount'] as int? ?? 0;
    
    if (_shouldRetry(err) && retryCount < maxRetries) {
      err.requestOptions.extra['retryCount'] = retryCount + 1;
      
      await Future.delayed(retryDelay * (retryCount + 1));
      
      try {
        final response = await Dio().fetch(err.requestOptions);
        handler.resolve(response);
        return;
      } catch (e) {
        handler.next(err);
        return;
      }
    }
    
    handler.next(err);
  }
  
  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
           err.type == DioExceptionType.sendTimeout ||
           err.type == DioExceptionType.receiveTimeout ||
           err.type == DioExceptionType.connectionError ||
           (err.type == DioExceptionType.badResponse && 
            (err.response?.statusCode == 500 || err.response?.statusCode == 502 || err.response?.statusCode == 503));
  }
}

// Error Interceptor
class _ErrorInterceptor extends Interceptor {
  final Logger _logger;
  
  _ErrorInterceptor(this._logger);
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Log detailed error information
    _logger.error('Detailed API Error', error: err);
    
    // Add additional context
    err.requestOptions.extra['errorContext'] = {
      'timestamp': DateTime.now().toIso8601String(),
      'url': err.requestOptions.uri.toString(),
      'method': err.requestOptions.method,
      'headers': err.requestOptions.headers,
    };
    
    handler.next(err);
  }
} 