import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthInterceptor {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  
  /// Enhanced HTTP GET request with automatic token injection
  static Future<http.Response> get(
    Uri url, {
    Map<String, String>? headers,
    Duration? timeout,
    bool requireAuth = true,
  }) async {
    final requestHeaders = Map<String, String>.from(headers ?? {});
    requestHeaders['Content-Type'] = 'application/json';
    
    if (requireAuth) {
      final token = await _storage.read(key: 'auth_token');
      if (token != null) {
        requestHeaders['Authorization'] = 'Bearer $token';
      }
    }
    
    if (timeout != null) {
      return await http.get(url, headers: requestHeaders).timeout(timeout);
    }
    return await http.get(url, headers: requestHeaders);
  }
  
  /// Enhanced HTTP POST request with automatic token injection
  static Future<http.Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
    Duration? timeout,
    bool requireAuth = true,
  }) async {
    final requestHeaders = Map<String, String>.from(headers ?? {});
    requestHeaders['Content-Type'] = 'application/json';
    
    if (requireAuth) {
      final token = await _storage.read(key: 'auth_token');
      if (token != null) {
        requestHeaders['Authorization'] = 'Bearer $token';
      }
    }
    
    if (timeout != null) {
      return await http.post(
        url,
        headers: requestHeaders,
        body: body,
        encoding: encoding,
      ).timeout(timeout);
    }
    return await http.post(
      url,
      headers: requestHeaders,
      body: body,
      encoding: encoding,
    );
  }
  
  /// Enhanced HTTP PUT request with automatic token injection
  static Future<http.Response> put(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
    Duration? timeout,
    bool requireAuth = true,
  }) async {
    final requestHeaders = Map<String, String>.from(headers ?? {});
    requestHeaders['Content-Type'] = 'application/json';
    
    if (requireAuth) {
      final token = await _storage.read(key: 'auth_token');
      if (token != null) {
        requestHeaders['Authorization'] = 'Bearer $token';
      }
    }
    
    if (timeout != null) {
      return await http.put(
        url,
        headers: requestHeaders,
        body: body,
        encoding: encoding,
      ).timeout(timeout);
    }
    return await http.put(
      url,
      headers: requestHeaders,
      body: body,
      encoding: encoding,
    );
  }
  
  /// Enhanced HTTP DELETE request with automatic token injection
  static Future<http.Response> delete(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
    Duration? timeout,
    bool requireAuth = true,
  }) async {
    final requestHeaders = Map<String, String>.from(headers ?? {});
    requestHeaders['Content-Type'] = 'application/json';
    
    if (requireAuth) {
      final token = await _storage.read(key: 'auth_token');
      if (token != null) {
        requestHeaders['Authorization'] = 'Bearer $token';
      }
    }
    
    if (timeout != null) {
      return await http.delete(
        url,
        headers: requestHeaders,
        body: body,
        encoding: encoding,
      ).timeout(timeout);
    }
    return await http.delete(
      url,
      headers: requestHeaders,
      body: body,
      encoding: encoding,
    );
  }
  
  /// Check if token is available and valid
  static Future<bool> hasValidToken() async {
    final token = await _storage.read(key: 'auth_token');
    return token != null && token.isNotEmpty;
  }
  
  /// Get current token
  static Future<String?> getCurrentToken() async {
    return await _storage.read(key: 'auth_token');
  }
}
