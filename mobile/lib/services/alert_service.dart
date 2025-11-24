import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class AlertService {
  final String baseUrl = "http://127.0.0.1:8000/api/v1";

  Future<Map<String, dynamic>> submitAlert({
    required String rutaId,
    required String tipoAlerta,
    required String descripcion,
    double? latitud,
    double? longitud,
  }) async {
    final auth = AuthService();
    if (!auth.isLoggedIn) {
      throw Exception('Authentication required to submit alerts');
    }

    print('Submitting alert with token: ${auth.token?.substring(0, 20)}...');
    
    final url = Uri.parse('$baseUrl/alertas/');
    
    final body = {
      'ruta_id': rutaId,
      'tipo_alerta': tipoAlerta,
      'descripcion_texto': descripcion,
      'latitud': latitud ?? 0.0,
      'longitud': longitud ?? 0.0,
    };

    print('Request body: $body');

    var response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer ${auth.token}',
      },
      body: json.encode(body),
    );

    print('Response status: ${response.statusCode}');

    // If token expired (401), try to refresh and retry
    if (response.statusCode == 401) {
      print('Token expired, attempting refresh...');
      final refreshed = await auth.refreshAccessToken();
      
      if (refreshed) {
        print('Token refreshed successfully, retrying request...');
        // Retry the request with new token
        response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer ${auth.token}',
          },
          body: json.encode(body),
        );
        print('Retry response status: ${response.statusCode}');
      } else {
        throw Exception('Session expired. Please log in again.');
      }
    }

    print('Response body: ${response.body}');

    final decoded = json.decode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw Exception('Unexpected response format');
    }

    String message = 'Failed to submit alert';
    if (decoded is Map<String, dynamic>) {
      // Check for specific error messages
      if (decoded['error'] != null) {
        message = decoded['error'].toString();
      } else if (decoded['detail'] != null) {
        message = decoded['detail'].toString();
      } else if (decoded['message'] != null) {
        message = decoded['message'].toString();
      } else {
        // Try to get first error from any field
        for (var key in decoded.keys) {
          final value = decoded[key];
          if (value is List && value.isNotEmpty) {
            message = '$key: ${value.first}';
            break;
          } else if (value is String) {
            message = '$key: $value';
            break;
          }
        }
      }
    }
    
    throw Exception(message);
  }

  Future<List<Map<String, dynamic>>> fetchAlertsForRoute(String rutaId) async {
    final url = Uri.parse('$baseUrl/alertas/?ruta_id=$rutaId');
    
    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      if (decoded is List) {
        return decoded.cast<Map<String, dynamic>>();
      }
      throw Exception('Unexpected response format');
    }

    throw Exception('Failed to load alerts');
  }
}
