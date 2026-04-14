import 'package:flutter/material.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/user_repository.dart';
import '../data/models/user.dart';
import '../core/exceptions/app_exceptions.dart';

class AuthProvider extends ChangeNotifier {
  
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  
  // Login
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await AuthRepository.login(email, password);
      _user = response['user'] as User?;
      notifyListeners();
      return true;
    } on NetworkException {
      _errorMessage = 'فشل الاتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';
      notifyListeners();
    } on TimeoutException {
      _errorMessage = 'استغرق الطلب وقتاً طويلاً. حاول مرة أخرى.';
      notifyListeners();
    } on UnauthorisedException {
      _errorMessage = 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
      notifyListeners();
    } on InvalidInputException {
      _errorMessage = 'البيانات المدخلة غير صالحة.';
      notifyListeners();
    } on ServerException {
      _errorMessage = 'مشكلة في السيرفر. يرجى المحاولة لاحقاً.';
      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
    return false;
  }
  
  // Register
  Future<bool> register(String name, String email, String password, String phone) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await AuthRepository.register(email, password, name, phone);
      _user = response['user'] as User?;
      notifyListeners();
      return true;
    } on NetworkException {
      _errorMessage = 'فشل الاتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';
      notifyListeners();
    } on TimeoutException {
      _errorMessage = 'استغرق الطلب وقتاً طويلاً. حاول مرة أخرى.';
      notifyListeners();
    } on InvalidInputException {
      _errorMessage = 'البيانات المدخلة غير صالحة أو البريد الإلكتروني مستخدم.';
      notifyListeners();
    } on ServerException {
      _errorMessage = 'مشكلة في السيرفر. يرجى المحاولة لاحقاً.';
      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
    return false;
  }
  
  // Logout
  Future<void> logout() async {
    _setLoading(true);
    
    try {
      await AuthRepository.logout();
      _user = null;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      // Even if logout fails on server, clear local session
      _user = null;
      _errorMessage = null;
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Check authentication status (Auto-login)
  Future<bool> checkAuthStatus() async {
    _setLoading(true);
    
    try {
      final isAuth = await AuthRepository.checkAuthStatus();
      
      if (isAuth) {
        _user = await AuthRepository.getUserProfile();
        if (_user != null) {
          notifyListeners();
          return true;
        }
      }
      
      // If authentication fails, clear any stale data
      await AuthRepository.logout();
      _user = null;
      notifyListeners();
      return false;
    } catch (e) {
      // Clear any corrupted authentication data
      await AuthRepository.logout();
      _user = null;
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Update user profile
  Future<bool> updateProfile(Map<String, dynamic> userData) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      if (_user == null) {
        _errorMessage = 'لا يوجد مستخدم مسجل دخوله';
        notifyListeners();
        return false;
      }
      
      final response = await UserRepository.updateUser(_user!.id, _user!.copyWith(
        name: userData['name'],
        email: userData['email'],
        phone: userData['phone'],
      ));
      
      _user = response['user'] as User?;
      notifyListeners();
      return true;
    } on NetworkException {
      _errorMessage = 'فشل الاتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';
      notifyListeners();
    } on TimeoutException {
      _errorMessage = 'استغرق الطلب وقتاً طويلاً. حاول مرة أخرى.';
      notifyListeners();
    } on UnauthorisedException {
      _errorMessage = 'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';
      notifyListeners();
    } on InvalidInputException {
      _errorMessage = 'البيانات المدخلة غير صالحة.';
      notifyListeners();
    } on ServerException {
      _errorMessage = 'مشكلة في السيرفر. يرجى المحاولة لاحقاً.';
      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
    return false;
  }
  
  // Change password
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      // This would need to be implemented in AuthRepository
      // For now, return false as not implemented
      _errorMessage = 'هذه الميزة غير متاحة حالياً';
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء تغيير كلمة المرور';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Reset password
  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      // This would need to be implemented in AuthRepository
      // For now, return false as not implemented
      _errorMessage = 'هذه الميزة غير متاحة حالياً';
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء إعادة تعيين كلمة المرور';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
