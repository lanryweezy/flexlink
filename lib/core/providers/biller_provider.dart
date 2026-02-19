import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';
import '../models/biller_transaction.dart';
import '../models/api_response.dart';

class BillerProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  String? _authToken;
  
  // State
  bool _isLoading = false;
  String? _error;
  List<BillerTransaction> _transactions = [];
  Map<String, dynamic> _lastTransaction = {};
  
  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<BillerTransaction> get transactions => _transactions;
  Map<String, dynamic> get lastTransaction => _lastTransaction;
  
  // Set auth token for API calls
  void setAuthToken(String token) {
    _authToken = token;
    _apiService.setAuthToken(token);
  }
  
  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
  
  // Buy Airtime
  Future<ApiResponse<Map<String, dynamic>>> buyAirtime({
    required String phoneNumber,
    required double amount,
    required String network,
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      final response = await _apiService.post(
        '/billers/buy-airtime',
        data: {
          'phone_number': phoneNumber,
          'amount': amount,
          'network': network.toLowerCase(),
        },
        headers: _getAuthHeaders(),
      );
      
      if (response.isSuccess) {
        _lastTransaction = response.data!;
        _addTransaction(BillerTransaction(
          id: response.data!['reference'],
          type: 'airtime',
          amount: amount,
          status: response.data!['status'],
          details: {
            'phone_number': phoneNumber,
            'network': network,
          },
          timestamp: DateTime.now(),
        ));
        
        _setLoading(false);
        return ApiResponse.success(response.data!);
      } else {
        _setError(response.message ?? 'Airtime purchase failed');
        return ApiResponse.error(response.message ?? 'Airtime purchase failed');
      }
    } catch (e) {
      _handleError(e, 'Airtime purchase failed');
      return ApiResponse.error(_error!);
    }
  }
  
  // Buy Data
  Future<ApiResponse<Map<String, dynamic>>> buyData({
    required String phoneNumber,
    required double amount,
    required String network,
    required String bundle,
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      final response = await _apiService.post(
        '/billers/buy-data',
        data: {
          'phone_number': phoneNumber,
          'amount': amount,
          'network': network.toLowerCase(),
          'bundle': bundle.toLowerCase(),
        },
        headers: _getAuthHeaders(),
      );
      
      if (response.isSuccess) {
        _lastTransaction = response.data!;
        _addTransaction(BillerTransaction(
          id: response.data!['reference'],
          type: 'data',
          amount: amount,
          status: response.data!['status'],
          details: {
            'phone_number': phoneNumber,
            'network': network,
            'bundle': bundle,
          },
          timestamp: DateTime.now(),
        ));
        
        _setLoading(false);
        return ApiResponse.success(response.data!);
      } else {
        _setError(response.message ?? 'Data purchase failed');
        return ApiResponse.error(response.message ?? 'Data purchase failed');
      }
    } catch (e) {
      _handleError(e, 'Data purchase failed');
      return ApiResponse.error(_error!);
    }
  }
  
  // Pay Electricity
  Future<ApiResponse<Map<String, dynamic>>> payElectricity({
    required String meterNumber,
    required double amount,
    required String disco,
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      final response = await _apiService.post(
        '/billers/buy-electricity',
        data: {
          'meter_number': meterNumber,
          'amount': amount,
          'disco': disco.toLowerCase(),
        },
        headers: _getAuthHeaders(),
      );
      
      if (response.isSuccess) {
        _lastTransaction = response.data!;
        _addTransaction(BillerTransaction(
          id: response.data!['reference'],
          type: 'electricity',
          amount: amount,
          status: response.data!['status'],
          details: {
            'meter_number': meterNumber,
            'disco': disco,
          },
          timestamp: DateTime.now(),
        ));
        
        _setLoading(false);
        return ApiResponse.success(response.data!);
      } else {
        _setError(response.message ?? 'Electricity payment failed');
        return ApiResponse.error(response.message ?? 'Electricity payment failed');
      }
    } catch (e) {
      _handleError(e, 'Electricity payment failed');
      return ApiResponse.error(_error!);
    }
  }
  
  // Verify Transaction
  Future<ApiResponse<Map<String, dynamic>>> verifyTransaction(String reference) async {
    try {
      final response = await _apiService.get(
        '/billers/verify/$reference',
        headers: _getAuthHeaders(),
      );
      
      if (response.isSuccess) {
        // Update transaction status if changed
        _updateTransactionStatus(reference, response.data!['transaction_status']);
        return ApiResponse.success(response.data!);
      } else {
        return ApiResponse.error(response.message ?? 'Transaction verification failed');
      }
    } catch (e) {
      _handleError(e, 'Transaction verification failed');
      return ApiResponse.error(_error!);
    }
  }
  
  // Get Transaction History
  Future<ApiResponse<List<BillerTransaction>>> getTransactionHistory({
    String? type,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 20,
    int offset = 0,
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      final queryParams = <String, dynamic>{
        'limit': limit,
        'offset': offset,
      };
      
      if (type != null) queryParams['type'] = type;
      if (status != null) queryParams['status'] = status;
      if (startDate != null) queryParams['start_date'] = startDate.toIso8601String().split('T')[0];
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String().split('T')[0];
      
      final response = await _apiService.get(
        '/billers/transactions',
        queryParameters: queryParams,
        headers: _getAuthHeaders(),
      );
      
      if (response.isSuccess) {
        final transactions = (response.data!['transactions'] as List)
            .map((json) => BillerTransaction.fromJson(json))
            .toList();
        
        _transactions = transactions;
        _setLoading(false);
        return ApiResponse.success(transactions);
      } else {
        _setError(response.message ?? 'Failed to load transactions');
        return ApiResponse.error(response.message ?? 'Failed to load transactions');
      }
    } catch (e) {
      _handleError(e, 'Failed to load transactions');
      return ApiResponse.error(_error!);
    }
  }
  
  // Get Available Services
  Future<ApiResponse<Map<String, dynamic>>> getAvailableServices() async {
    try {
      final response = await _apiService.get('/billers/services');
      
      if (response.isSuccess) {
        return ApiResponse.success(response.data!);
      } else {
        return ApiResponse.error(response.message ?? 'Failed to load services');
      }
    } catch (e) {
      _handleError(e, 'Failed to load services');
      return ApiResponse.error(_error!);
    }
  }
  
  // Retry Failed Transaction
  Future<ApiResponse<Map<String, dynamic>>> retryTransaction(String reference) async {
    _setLoading(true);
    _clearError();
    
    try {
      // First verify the transaction
      final verifyResponse = await verifyTransaction(reference);
      
      if (verifyResponse.isSuccess) {
        final transaction = verifyResponse.data!;
        
        // If still failed, retry based on type
        if (transaction['transaction_status'] == 'failed') {
          final transactionType = transaction['type'];
          final metadata = transaction['metadata'] ?? {};
          
          switch (transactionType) {
            case 'airtime':
              return await buyAirtime(
                phoneNumber: metadata['phone_number'] ?? '',
                amount: transaction['amount']?.toDouble() ?? 0,
                network: metadata['network'] ?? '',
              );
            case 'data':
              return await buyData(
                phoneNumber: metadata['phone_number'] ?? '',
                amount: transaction['amount']?.toDouble() ?? 0,
                network: metadata['network'] ?? '',
                bundle: metadata['bundle'] ?? '',
              );
            case 'electricity':
              return await payElectricity(
                meterNumber: metadata['meter_number'] ?? '',
                amount: transaction['amount']?.toDouble() ?? 0,
                disco: metadata['disco'] ?? '',
              );
            default:
              _setError('Unsupported transaction type for retry');
              return ApiResponse.error(_error!);
          }
        } else {
          _setLoading(false);
          return ApiResponse.success(transaction);
        }
      } else {
        _setError(verifyResponse.message ?? 'Failed to verify transaction');
        return ApiResponse.error(_error!);
      }
    } catch (e) {
      _handleError(e, 'Transaction retry failed');
      return ApiResponse.error(_error!);
    }
  }
  
  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  void _setError(String error) {
    _error = error;
    _isLoading = false;
    notifyListeners();
  }
  
  void _clearError() {
    _error = null;
  }
  
  Map<String, String> _getAuthHeaders() {
    return _authToken != null ? {'Authorization': 'Bearer $_authToken'} : {};
  }
  
  void _handleError(dynamic error, String defaultMessage) {
    _isLoading = false;
    
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          _error = 'Connection timeout. Please check your internet connection.';
          break;
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final responseData = error.response?.data;
          
          if (statusCode == 401) {
            _error = 'Authentication failed. Please login again.';
          } else if (statusCode == 403) {
            _error = 'Access denied. You don\'t have permission for this action.';
          } else if (statusCode == 404) {
            _error = 'Service not found. Please try again later.';
          } else if (statusCode == 422) {
            final details = responseData?['details'] as List?;
            if (details != null && details.isNotEmpty) {
              _error = details.first['message'] ?? 'Invalid input data.';
            } else {
              _error = responseData?['message'] ?? 'Invalid input data.';
            }
          } else if (statusCode == 429) {
            _error = 'Too many requests. Please wait a moment and try again.';
          } else if (statusCode == 500) {
            _error = 'Server error. Please try again later.';
          } else {
            _error = responseData?['message'] ?? defaultMessage;
          }
          break;
        case DioExceptionType.cancel:
          _error = 'Request cancelled.';
          break;
        case DioExceptionType.connectionError:
          _error = 'No internet connection. Please check your network.';
          break;
        default:
          _error = defaultMessage;
      }
    } else {
      _error = error.toString();
    }
    
    notifyListeners();
  }
  
  void _addTransaction(BillerTransaction transaction) {
    _transactions.insert(0, transaction);
    notifyListeners();
  }
  
  void _updateTransactionStatus(String reference, String status) {
    final index = _transactions.indexWhere((t) => t.id == reference);
    if (index != -1) {
      _transactions[index] = _transactions[index].copyWith(status: status);
      notifyListeners();
    }
  }
  
  // Clear all data
  void clear() {
    _transactions.clear();
    _lastTransaction.clear();
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
} 