// ignore_for_file: avoid_print

import 'package:http/http.dart' as http;
import '../exceptions/app_exceptions.dart';
import '../../data/services/api_service.dart';

class ErrorHandlerTest {
  static Future<void> testErrorHandling() async {
    print('=== اختبار معالجة الأخطاء المركزية ===');
    
    // Test 1: Network error simulation
    print('\n1. اختبار خطأ الشبكة:');
    try {
      // Simulate network error by calling API with invalid URL
      await ApiService.getDashboardData();
    } on NetworkException catch (e) {
      print('✅ تم التقاط NetworkException: ${e.message}');
    } catch (e) {
      print('❌ لم يتم التقاط NetworkException: $e');
    }
    
    // Test 2: Timeout error simulation
    print('\n2. اختبار خطأ المهلة:');
    try {
      // This should timeout if server is not responding
      await ApiService.getUsers();
    } on TimeoutException catch (e) {
      print('✅ تم التقاط TimeoutException: ${e.message}');
    } catch (e) {
      print('❌ لم يتم التقاط TimeoutException: $e');
    }
    
    // Test 3: Server error simulation
    print('\n3. اختبار خطأ السيرفر:');
    try {
      // This would normally trigger a 500 error if server has issues
      await ApiService.getReports();
    } on ServerException catch (e) {
      print('✅ تم التقاط ServerException: ${e.message}');
    } on AppException catch (e) {
      print('✅ تم التقاط AppException: ${e.message}');
    } catch (e) {
      print('❌ لم يتم التقاط ServerException: $e');
    }
    
    print('\n=== انتهى الاختبار ===');
  }
  
  // Test specific status codes
  static void testStatusCodeHandling() {
    print('\n=== اختبار معالجة أكواد الحالة ===');
    
    final testCases = [
      {'code': 200, 'expected': 'Success'},
      {'code': 400, 'expected': 'BadRequestException'},
      {'code': 401, 'expected': 'UnauthorisedException'},
      {'code': 403, 'expected': 'UnauthorisedException'},
      {'code': 404, 'expected': 'ResourceNotFoundException'},
      {'code': 408, 'expected': 'TimeoutException'},
      {'code': 422, 'expected': 'InvalidInputException'},
      {'code': 500, 'expected': 'ServerException'},
      {'code': 502, 'expected': 'ServerException'},
      {'code': 503, 'expected': 'ServerException'},
      {'code': 504, 'expected': 'TimeoutException'},
      {'code': 999, 'expected': 'FetchDataException'},
    ];
    
    for (var testCase in testCases) {
      final code = testCase['code'] as int;
      final expected = testCase['expected'] as String;
      
      try {
        // Create a mock response
        final response = http.Response('Test response', code);
        ApiService.returnResponse(response);
        print('✅ كود $code: نجاح (متوقع)');
      } on AppException catch (e) {
        final actualType = e.runtimeType.toString();
        if (actualType.contains(expected) || expected == 'Success') {
          print('✅ كود $code: $actualType (متوقع)');
        } else {
          print('❌ كود $code: $actualType (متوقع: $expected)');
        }
      } catch (e) {
        print('❌ كود $code: خطأ غير متوقع: $e');
      }
    }
    
    print('\n=== انتهى اختبار أكواد الحالة ===');
  }
}
