import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../core/exceptions/app_exceptions.dart';
import 'auth_interceptor.dart';

class ApiService {
  static const String _baseUrl = 'http://localhost:8000/api';
  
  static String get baseUrl => _baseUrl;

  // Centralized error handling function
  static dynamic returnResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return response.body;
      case 400:
        throw BadRequestException("طلب غير صالح", response.statusCode);
      case 401:
        throw UnauthorisedException("انتهت الجلسة، سجل دخولك", response.statusCode);
      case 403:
        throw UnauthorisedException("ليس لديك صلاحية للوصول", response.statusCode);
      case 404:
        throw ResourceNotFoundException("المورد المطلوب غير موجود", response.statusCode);
      case 408:
        throw TimeoutException("انتهت مهلة الطلب", response.statusCode);
      case 422:
        throw InvalidInputException("البيانات المدخلة غير صالحة", response.statusCode);
      case 500:
        throw ServerException("خطأ داخلي في السيرفر", response.statusCode);
      case 502:
        throw ServerException("سيرفر البوابة غير متاح", response.statusCode);
      case 503:
        throw ServerException("الخدمة غير متاحة حالياً", response.statusCode);
      case 504:
        throw TimeoutException("انتهت مهلة البوابة", response.statusCode);
      default:
        throw FetchDataException("حدث خطأ أثناء الاتصال: ${response.statusCode}", response.statusCode);
    }
  }

  static Future<bool> checkConnection() async {
    try {
      final response = await AuthInterceptor.get(
        Uri.parse('$_baseUrl/health_check.php'),
        timeout: const Duration(seconds: 5),
        requireAuth: false, // Health check doesn't require auth
      );

      returnResponse(response);
      return true;
    } on TimeoutException {
      return false;
    } on NetworkException {
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> getUsers() async {
    try {
      final response = await AuthInterceptor.get(
        Uri.parse('$_baseUrl/users.php'),
        timeout: const Duration(seconds: 10),
      );

      final responseBody = returnResponse(response);
      return json.decode(responseBody);
    } on TimeoutException {
      throw TimeoutException("انتهت مهلة الاتصال أثناء جلب المستخدمين");
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final response = await AuthInterceptor.get(
        Uri.parse('$_baseUrl/dashboard.php'),
        timeout: const Duration(seconds: 10),
      );

      final responseBody = returnResponse(response);
      return json.decode(responseBody);
    } on TimeoutException {
      throw TimeoutException("انتهت مهلة الاتصال أثناء جلب بيانات لوحة التحكم");
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> createUser(Map<String, dynamic> userData) async {
    try {
      final response = await AuthInterceptor.post(
        Uri.parse('$_baseUrl/create_user.php'),
        body: json.encode(userData),
        timeout: const Duration(seconds: 15),
      );

      final responseBody = returnResponse(response);
      return json.decode(responseBody);
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updateUser(String userId, Map<String, dynamic> userData) async {
    try {
      final response = await AuthInterceptor.put(
        Uri.parse('$_baseUrl/update_user.php'),
        body: json.encode({'id': userId, ...userData}),
        timeout: const Duration(seconds: 15),
      );

      final responseBody = returnResponse(response);
      return json.decode(responseBody);
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> deleteUser(String userId) async {
    try {
      final response = await AuthInterceptor.delete(
        Uri.parse('$_baseUrl/delete_user.php'),
        body: json.encode({'id': userId}),
        timeout: const Duration(seconds: 15),
      );

      final responseBody = returnResponse(response);
      return json.decode(responseBody);
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getReports() async {
    try {
      final response = await AuthInterceptor.get(
        Uri.parse('$_baseUrl/reports.php'),
        timeout: const Duration(seconds: 10),
      );

      final responseBody = returnResponse(response);
      return json.decode(responseBody);
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getAnalytics() async {
    try {
      final response = await AuthInterceptor.get(
        Uri.parse('$_baseUrl/analytics.php'),
        timeout: const Duration(seconds: 10),
      );

      final responseBody = returnResponse(response);
      return json.decode(responseBody);
    } catch (e) {
      rethrow;
    }
  }
}
