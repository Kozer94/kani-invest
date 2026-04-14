// Custom exceptions for centralized error handling
class AppException implements Exception {
  final String message;
  final String prefix;
  final int? statusCode;

  AppException(this.message, [this.prefix = '', this.statusCode]);

  @override
  String toString() {
    return "$prefix$message";
  }
}

class FetchDataException extends AppException {
  FetchDataException(String message, [int? statusCode]) 
      : super(message, "خطأ في الاتصال: ", statusCode);
}

class BadRequestException extends AppException {
  BadRequestException(String message, [int? statusCode]) 
      : super(message, "طلب غير صالح: ", statusCode);
}

class UnauthorisedException extends AppException {
  UnauthorisedException(String message, [int? statusCode]) 
      : super(message, "غير مصرح: ", statusCode);
}

class InvalidInputException extends AppException {
  InvalidInputException(String message, [int? statusCode]) 
      : super(message, "مدخلات غير صالحة: ", statusCode);
}

class ResourceNotFoundException extends AppException {
  ResourceNotFoundException(String message, [int? statusCode]) 
      : super(message, "المورد غير موجود: ", statusCode);
}

class ServerException extends AppException {
  ServerException(String message, [int? statusCode]) 
      : super(message, "خطأ في السيرفر: ", statusCode);
}

class NetworkException extends AppException {
  NetworkException(String message, [int? statusCode]) 
      : super(message, "خطأ في الشبكة: ", statusCode);
}

class TimeoutException extends AppException {
  TimeoutException(String message, [int? statusCode]) 
      : super(message, "انتهت مهلة الاتصال: ", statusCode);
}
