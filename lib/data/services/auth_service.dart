import 'dart:developer';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthService {
  static const String _baseUrl = 'http://localhost/php-backend/api';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<bool> checkAuthStatus() async {
    final token = await _storage.read(key: 'auth_token');
    return token != null;
  }

  static Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        
        // Save token and user data if login successful
        if (responseData['success'] == true && responseData['data'] != null) {
          final token = responseData['data']['token']?.toString();
          final userData = responseData['data']['user'];
          
          if (token != null) {
            await saveAuthToken(token, userData['email']?.toString() ?? email);
            await saveUserData(userData);
          }
        }
        
        return responseData;
      }
    } catch (e) {
      log('Login error: $e', error: e);
    }
    
    return null;
  }

  static Future<Map<String, dynamic>?> register(String email, String password, String name, String phone) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/register.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
          'name': name,
          'phone': phone,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        
        // Save token and user data if registration successful
        if (responseData['success'] == true && responseData['data'] != null) {
          final token = responseData['data']['token']?.toString();
          final userData = responseData['data']['user'];
          
          if (token != null) {
            await saveAuthToken(token, userData['email']?.toString() ?? email);
            await saveUserData(userData);
          }
        }
        
        return responseData;
      }
    } catch (e) {
      log('Registration error: $e', error: e);
    }
    
    return null;
  }

  static Future<void> logout() async {
    await _storage.deleteAll(); // Clear all stored data including token and session
  }

  static Future<Map<String, dynamic>?> getUserProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/profile.php'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      log('Profile error: $e', error: e);
    }
    
    return null;
  }

  static Future<void> saveAuthToken(String token, String email) async {
    await _storage.write(key: 'auth_token', value: token);
    await _storage.write(key: 'user_email', value: email);
  }

  static Future<String?> getAuthToken() async {
    return await _storage.read(key: 'auth_token');
  }

  static Future<String?> getUserEmail() async {
    return await _storage.read(key: 'user_email');
  }

  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    await _storage.write(key: 'user_data', value: json.encode(userData));
  }

  static Future<Map<String, dynamic>?> getUserData() async {
    final userDataString = await _storage.read(key: 'user_data');
    if (userDataString != null) {
      try {
        return json.decode(userDataString);
      } catch (e) {
        log('Error parsing user data: $e', error: e);
      }
    }
    return null;
  }

  }
