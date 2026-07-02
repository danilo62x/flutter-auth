import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:auth/data/models/user_api_model.dart';

/// Stateless service wrapping the auth HTTP endpoints.
///
/// Every method demonstrates the `http` skill (POST/GET with JSON). The demo
/// repository fabricates responses so the template runs with no backend, but
/// these are the real calls you'd wire against a live API.
class AuthApiService {
  AuthApiService({http.Client? client, this.baseUrl = 'https://api.example.com'})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Future<UserApiModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode != 200) {
      throw Exception('Login failed (${response.statusCode})');
    }
    return UserApiModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<UserApiModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Register failed (${response.statusCode})');
    }
    return UserApiModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> requestPasswordReset(String email) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    if (response.statusCode != 200) {
      throw Exception('Reset request failed (${response.statusCode})');
    }
  }

  Future<bool> verifyCode({required String email, required String code}) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/verify-otp'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'code': code}),
    );
    return response.statusCode == 200;
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/reset-password'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'code': code, 'password': newPassword}),
    );
    if (response.statusCode != 200) {
      throw Exception('Reset failed (${response.statusCode})');
    }
  }

  Future<UserApiModel> updateProfile({
    required String id,
    required String name,
    required String phone,
    required List<String> interests,
  }) async {
    final response = await _client.put(
      Uri.parse('$baseUrl/users/$id'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'phone': phone, 'interests': interests}),
    );
    if (response.statusCode != 200) {
      throw Exception('Profile update failed (${response.statusCode})');
    }
    return UserApiModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
