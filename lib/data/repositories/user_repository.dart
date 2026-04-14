import '../models/user.dart';
import '../services/api_service.dart';

class UserRepository {
  static Future<List<User>> getUsers() async {
    final response = await ApiService.getUsers();
    
    if (response['success'] == true) {
      final usersList = response['users'] as List<dynamic>? ?? [];
      return usersList.map((userJson) => User.fromJson(userJson)).toList();
    }
    
    return [];
  }

  static Future<Map<String, dynamic>> createUser(User user) async {
    final response = await ApiService.createUser(user.toJson());
    
    if (response['success'] == true) {
      return {
        'success': true,
        'message': response['message'] ?? 'User created successfully',
        'user': User.fromJson(response['user'] ?? {}),
      };
    }
    
    return {
      'success': false, 
      'message': response['message'] ?? 'Failed to create user'
    };
  }

  static Future<Map<String, dynamic>> updateUser(String userId, User user) async {
    final response = await ApiService.updateUser(userId, user.toJson());
    
    if (response['success'] == true) {
      return {
        'success': true,
        'message': response['message'] ?? 'User updated successfully',
        'user': User.fromJson(response['user'] ?? {}),
      };
    }
    
    return {
      'success': false, 
      'message': response['message'] ?? 'Failed to update user'
    };
  }

  static Future<Map<String, dynamic>> deleteUser(String userId) async {
    final response = await ApiService.deleteUser(userId);
    
    if (response['success'] == true) {
      return {
        'success': true,
        'message': response['message'] ?? 'User deleted successfully',
      };
    }
    
    return {
      'success': false, 
      'message': response['message'] ?? 'Failed to delete user'
    };
  }
}
