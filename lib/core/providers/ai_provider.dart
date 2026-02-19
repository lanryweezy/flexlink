import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../../features/ai/models/chat_message.dart';

class AIProvider with ChangeNotifier {
  final Dio _dio = Dio();
  
  List<ChatMessage> _chatHistory = [];
  bool _isLoading = false;
  String? _error;

  List<ChatMessage> get chatHistory => _chatHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  AIProvider() {
    _initializeDio();
  }

  void _initializeDio() {
    _dio.options.baseUrl = AppConstants.baseUrl;
    _dio.options.connectTimeout = AppConstants.requestTimeout;
    _dio.options.receiveTimeout = AppConstants.requestTimeout;
  }

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void addMessage(ChatMessage message) {
    _chatHistory.add(message);
    notifyListeners();
  }

  Future<String?> sendMessage(String message) async {
    _setLoading(true);
    _clearError();
    
    // Add user message to chat history
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      message: message,
      response: '',
      timestamp: DateTime.now(),
      isUser: true,
    );
    _chatHistory.add(userMessage);
    notifyListeners();
    
    try {
      final response = await _dio.post(
        AppConstants.aiEndpoint,
        data: {
          'message': message,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final aiResponse = data['full_response'] ?? data['summary'] ?? 'No response received';
        
        // Add AI response to chat history
        final aiMessage = ChatMessage(
          id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
          message: '',
          response: aiResponse,
          timestamp: DateTime.now(),
          isUser: false,
        );
        _chatHistory.add(aiMessage);
        
        notifyListeners();
        return aiResponse;
      }
    } on DioException catch (e) {
      _handleDioError(e);
    } catch (e) {
      _setError('An unexpected error occurred');
    } finally {
      _setLoading(false);
    }
    
    return null;
  }

  void clearChat() {
    _chatHistory.clear();
    notifyListeners();
  }

  void _handleDioError(DioException e) {
    if (e.response?.statusCode == 401) {
      _setError('Session expired. Please login again.');
    } else if (e.response?.statusCode == 503) {
      _setError('AI service is temporarily unavailable. Please try again later.');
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