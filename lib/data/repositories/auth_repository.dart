import '../models/user.dart';
import '../services/auth_service.dart';

class AuthRepository {
  static Future<bool> checkAuthStatus() async {
    return await AuthService.checkAuthStatus();
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await AuthService.login(email, password);
    
    if (response != null && response['success'] == true && response['data'] != null) {
      final token = response['data']['token']?.toString();
      final userData = response['data']['user'];
      
      if (token != null && userData != null) {
        return {
          'success': true,
          'user': User.fromJson(userData),
          'token': token,
        };
      }
    }
    
    return {'success': false, 'message': response?['message'] ?? 'Login failed'};
  }

  static Future<Map<String, dynamic>> register(String email, String password, String name, String phone) async {
    final response = await AuthService.register(email, password, name, phone);
    
    if (response != null && response['success'] == true && response['data'] != null) {
      final token = response['data']['token']?.toString();
      final userData = response['data']['user'];
      
      if (token != null && userData != null) {
        return {
          'success': true,
          'message': response['message'] ?? 'Registration successful',
          'user': User.fromJson(userData),
          'token': token,
        };
      }
    }
    
    return {'success': false, 'message': response?['message'] ?? 'Registration failed'};
  }

  static Future<void> logout() async {
    await AuthService.logout();
  }

  static Future<User?> getUserProfile() async {
    // First try to get cached user data
    final userData = await AuthService.getUserData();
    if (userData != null) {
      return User.fromJson(userData);
    }
    
    // If no cached data, try to fetch from server
    final token = await AuthService.getAuthToken();
    if (token == null) return null;
    
    final response = await AuthService.getUserProfile(token);
    if (response != null && response['success'] == true) {
      return User.fromJson(response['user'] ?? {});
    }
    
    return null;
  }

  static Future<String?> getCurrentToken() async {
    return await AuthService.getAuthToken();
  }

  static Future<String?> getCurrentUserEmail() async {
    return await AuthService.getUserEmail();
  }
}
