import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class AuthService {
  static Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/api/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 30));
      
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          // Store token
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(AppConstants.tokenKey, responseData['data']['token']);
          await prefs.setString(AppConstants.userKey, json.encode(responseData['data']['user']));
          return responseData;
        }
      }
      return null;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }
  
  static Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.tokenKey);
      await prefs.remove(AppConstants.userKey);
    } catch (e) {
      // Continue even if logout fails
    }
  }
  
  static Future<String?> getAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(AppConstants.tokenKey);
    } catch (e) {
      return null;
    }
  }
  
  static Future<Map<String, dynamic>?> getUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString(AppConstants.userKey);
      if (userString != null) {
        return json.decode(userString);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  static Future<String?> getUserEmail() async {
    try {
      final userData = await getUserData();
      return userData?['email'];
    } catch (e) {
      return null;
    }
  }
  
  static Future<bool> checkAuthStatus() async {
    try {
      final token = await getAuthToken();
      return token != null;
    } catch (e) {
      return false;
    }
  }
  
  static Future<Map<String, dynamic>?> getUserProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse(AppConstants.profileEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }
}
