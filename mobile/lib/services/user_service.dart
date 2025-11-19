import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class UserService {
  final String baseUrl = "http://127.0.0.1:8000/api/v1";

  Future<Map<String, dynamic>> fetchCurrentUser() async {
    final auth = AuthService();
    if (!auth.isLoggedIn) {
      throw Exception('Not authenticated');
    }
    final url = Uri.parse('$baseUrl/users/me/');
    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${auth.token}',
      },
    );
    final decoded = json.decode(response.body);
    if (response.statusCode == 200 && decoded is Map<String, dynamic>) {
      // Update cached user with extended fields
      auth.currentUser = {
        'user_id': decoded['id'] ?? decoded['user_id'],
        'email': decoded['email'],
        'nombre': decoded['nombre'] ?? _composeName(decoded),
        'role': decoded['role'],
        'phone': decoded['phone'],
        'avatar': decoded['avatar'],
        'consentimiento_informado': decoded['consentimiento_informado'],
        'created_at': decoded['created_at'],
        'updated_at': decoded['updated_at'],
      };
      return decoded;
    }
    String msg = 'Failed to load user';
    if (decoded is Map<String, dynamic>) {
      msg = (decoded['detail'] ?? decoded['message'] ?? msg).toString();
    }
    throw Exception(msg);
  }

  String _composeName(Map<String, dynamic> json) {
    final first = (json['first_name'] ?? '').toString().trim();
    final last = (json['last_name'] ?? '').toString().trim();
    final full = (json['full_name'] ?? '').toString().trim();
    if (full.isNotEmpty) return full;
    final joined = [first, last].where((e) => e.isNotEmpty).join(' ');
    return joined.isNotEmpty ? joined : (json['email'] ?? '').toString();
  }

  Future<Map<String, dynamic>> updateCurrentUser({
    String? name,
    String? email,
    String? phone,
    bool? consent,
    String? avatar,
  }) async {
    final auth = AuthService();
    if (!auth.isLoggedIn) {
      throw Exception('Not authenticated');
    }
    final url = Uri.parse('$baseUrl/users/update_profile/');
    String firstName = '';
    String lastName = '';
    if (name != null && name.trim().isNotEmpty) {
      final parts = name.trim().split(' ');
      firstName = parts.first;
      if (parts.length > 1) {
        lastName = parts.sublist(1).join(' ');
      }
    }
    final body = <String, dynamic>{};
    if (firstName.isNotEmpty) body['first_name'] = firstName;
    if (lastName.isNotEmpty) body['last_name'] = lastName;
    if (phone != null) body['phone'] = phone;
    if (email != null) body['email'] = email;
    if (consent != null) body['consentimiento_informado'] = consent;
    if (avatar != null) body['avatar'] = avatar;

    final response = await http.patch(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer ${auth.token}',
      },
      body: json.encode(body),
    );
    final decoded = json.decode(response.body);
    if (response.statusCode == 200 && decoded is Map<String, dynamic>) {
      // Merge into currentUser cache
      auth.currentUser = {
        ...?auth.currentUser,
        'user_id': decoded['id'] ?? decoded['user_id'] ?? auth.currentUser?['user_id'],
        'email': decoded['email'] ?? auth.currentUser?['email'],
        'nombre': decoded['nombre'] ?? auth.currentUser?['nombre'],
        'role': decoded['role'] ?? auth.currentUser?['role'],
        'phone': decoded['phone'] ?? auth.currentUser?['phone'],
        'avatar': decoded['avatar'] ?? auth.currentUser?['avatar'],
        'consentimiento_informado': decoded['consentimiento_informado'] ?? auth.currentUser?['consentimiento_informado'],
        'created_at': decoded['created_at'] ?? auth.currentUser?['created_at'],
        'updated_at': decoded['updated_at'] ?? auth.currentUser?['updated_at'],
      };
      return decoded;
    }
    String msg = 'Failed to update user';
    if (decoded is Map<String, dynamic>) {
      msg = (decoded['detail'] ?? decoded['message'] ?? msg).toString();
    }
    throw Exception(msg);
  }
}
