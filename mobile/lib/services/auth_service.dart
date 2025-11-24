import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final String baseUrl = "http://127.0.0.1:8000/api/v1";

  String? token;
  String? refreshToken;
  Map<String, dynamic>? currentUser;
  bool get isLoggedIn => (token ?? '').isNotEmpty;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/login/');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );

    final decoded = json.decode(response.body);

    if (response.statusCode == 200) {
      if (decoded is Map<String, dynamic>) {
        token = decoded['token'] as String?;
        refreshToken = decoded['refresh_token'] as String?;
        currentUser = {
          'user_id': decoded['user_id'],
          'nombre': decoded['nombre'],
          'email': decoded['email'],
          'role': decoded['role'],
        };
        await _persistSession();
        return decoded;
      }
      throw Exception('Unexpected login response shape');
    }

    String message = 'Login failed';
    if (decoded is Map<String, dynamic>) {
      message = (decoded['detail'] ?? decoded['message'] ?? message).toString();
    }
    throw Exception(message);
  }

  Future<Map<String, dynamic>> register({
    required String nombre,
    required String email,
    required String password,
    required String passwordConfirm,
    String? phone,
    required bool consentimiento,
    String? avatar,
  }) async {
    final url = Uri.parse('$baseUrl/auth/register/');
    final body = {
      'email': email,
      'password': password,
      'password_confirm': passwordConfirm,
      'nombre': nombre,
      'consentimiento_informado': consentimiento,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
    };
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: json.encode(body),
    );

    final decoded = json.decode(response.body);
    if (response.statusCode == 201 && decoded is Map<String, dynamic>) {
      token = decoded['token'] as String?;
      currentUser = {
        'user_id': decoded['turista_id'] ?? decoded['user_id'],
        'nombre': decoded['nombre'],
        'email': decoded['email'],
      };
      await _persistSession();
      
      // Update avatar after registration if provided
      if (avatar != null && avatar.isNotEmpty) {
        try {
          print('Updating avatar path: $avatar');
          await _updateAvatarPath(avatar);
          print('Avatar updated successfully');
        } catch (e) {
          // Continue even if avatar update fails
          print('Avatar update failed: $e');
        }
      }
      
      return decoded;
    }
    String message = 'Registration failed';
    if (decoded is Map<String, dynamic>) {
      message = (decoded['detail'] ?? decoded['message'] ?? decoded.toString()).toString();
    }
    throw Exception(message);
  }

  Future<void> _persistSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (token != null) await prefs.setString('auth_token', token!);
      if (refreshToken != null) {
        await prefs.setString('auth_refresh_token', refreshToken!);
      }
      if (currentUser != null) {
        await prefs.setString('auth_user', json.encode(currentUser));
      }
    } catch (_) {}
  }

  Future<void> loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString('auth_token');
      final savedRefresh = prefs.getString('auth_refresh_token');
      final savedUser = prefs.getString('auth_user');
      token = savedToken;
      refreshToken = savedRefresh;
      if (savedUser != null) {
        currentUser = json.decode(savedUser) as Map<String, dynamic>;
      }
    } catch (_) {
      token = null;
      refreshToken = null;
      currentUser = null;
    }
  }

  Future<void> clearSession() async {
    token = null;
    refreshToken = null;
    currentUser = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('auth_refresh_token');
      await prefs.remove('auth_user');
    } catch (_) {}
  }

  Future<bool> refreshAccessToken() async {
    if (refreshToken == null || refreshToken!.isEmpty) {
      return false;
    }

    try {
      final url = Uri.parse('$baseUrl/auth/refresh/');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'refresh_token': refreshToken,
        }),
      );

      final decoded = json.decode(response.body);
      if (response.statusCode == 200 && decoded is Map<String, dynamic>) {
        token = decoded['token'] as String?;
        // Some APIs also return a new refresh token
        if (decoded['refresh_token'] != null) {
          refreshToken = decoded['refresh_token'] as String?;
        }
        await _persistSession();
        return true;
      }
      return false;
    } catch (e) {
      print('Token refresh failed: $e');
      return false;
    }
  }

  Future<void> _updateAvatarPath(String avatarPath) async {
    if (!isLoggedIn) return;
    final url = Uri.parse('$baseUrl/users/update_profile/');
    final response = await http.patch(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({'avatar': avatarPath}),
    );
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      if (decoded is Map<String, dynamic> && decoded['avatar'] != null) {
        currentUser?['avatar'] = decoded['avatar'];
      }
    }
  }
}
