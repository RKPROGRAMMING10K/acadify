import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/user_model.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final _apiClient = ApiClient();
  final _storage = const FlutterSecureStorage();

  // Login
  Future<LoginResponse> login(String email, String password) async {
    try {
      print('🔐 Attempting login for: $email');
      print(
        '🌐 API URL: ${AppConstants.baseUrl}${AppConstants.authLoginEndpoint}',
      );

      final loginRequest = LoginRequest(email: email, password: password);
      print('📤 Request data: ${loginRequest.toJson()}');

      final response = await _apiClient.post(
        AppConstants.authLoginEndpoint,
        data: loginRequest.toJson(),
      );

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response data: ${response.data}');

      final loginResponse = LoginResponse.fromJson(response.data);

      // Store authentication data
      await _storeAuthData(loginResponse);

      print('✅ Login successful for role: ${loginResponse.role}');
      return loginResponse;
    } on DioException catch (e) {
      print('❌ DioException: ${e.type} - ${e.message}');
      print('❌ Response: ${e.response?.data}');
      throw _handleDioError(e);
    } catch (e) {
      print('❌ General error: $e');
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _apiClient.post(AppConstants.authLogoutEndpoint);
    } catch (e) {
      // Continue with logout even if API call fails
    } finally {
      await _clearAuthData();
    }
  }

  // Get current user
  Future<User> getCurrentUser() async {
    try {
      final response = await _apiClient.get(AppConstants.authMeEndpoint);
      return User.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Failed to get user: ${e.toString()}');
    }
  }

  // Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await _storage.read(key: AppConstants.tokenKey);
    if (token == null) return false;

    try {
      await getCurrentUser();
      return true;
    } catch (e) {
      // Token is invalid, clear auth data
      await _clearAuthData();
      return false;
    }
  }

  // Get stored user
  Future<User?> getStoredUser() async {
    final userJson = await _storage.read(key: AppConstants.userKey);
    if (userJson == null) return null;

    try {
      return User.fromJson(json.decode(userJson));
    } catch (e) {
      return null;
    }
  }

  // Get stored role
  Future<String?> getStoredRole() async {
    return await _storage.read(key: AppConstants.roleKey);
  }

  // Store authentication data
  Future<void> _storeAuthData(LoginResponse loginResponse) async {
    await _storage.write(
      key: AppConstants.tokenKey,
      value: loginResponse.token,
    );
    await _storage.write(key: AppConstants.roleKey, value: loginResponse.role);
    await _storage.write(
      key: AppConstants.userKey,
      value: json.encode(loginResponse.user.toJson()),
    );
  }

  // Clear authentication data
  Future<void> _clearAuthData() async {
    await _storage.delete(key: AppConstants.tokenKey);
    await _storage.delete(key: AppConstants.userKey);
    await _storage.delete(key: AppConstants.roleKey);

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Handle Dio errors
  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return Exception('Connection timeout');
      case DioExceptionType.sendTimeout:
        return Exception('Send timeout');
      case DioExceptionType.receiveTimeout:
        return Exception('Receive timeout');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data['message'] ?? 'Unknown error';
        return Exception('Error $statusCode: $message');
      case DioExceptionType.cancel:
        return Exception('Request was cancelled');
      case DioExceptionType.unknown:
        return Exception('Connection error');
      default:
        return Exception('Unknown error occurred');
    }
  }
}
