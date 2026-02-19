class ApiResponse<T> {
  final T? data;
  final String? message;
  final bool isSuccess;

  ApiResponse({this.data, this.message, required this.isSuccess});

  static ApiResponse<T> success<T>(T data) {
    return ApiResponse(data: data, isSuccess: true);
  }

  static ApiResponse<T> error<T>(String message) {
    return ApiResponse(message: message, isSuccess: false);
  }
}
