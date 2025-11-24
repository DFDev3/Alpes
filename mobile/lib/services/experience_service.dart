import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ExperienceService {
  final String baseUrl = "http://127.0.0.1:8000/api/v1";

  Future<Map<String, dynamic>> submitExperience({
    required String rutaId,
    required int calificacion,
    required String textoExperiencia,
    double? latitud,
    double? longitud,
  }) async {
    final auth = AuthService();
    if (!auth.isLoggedIn) {
      throw Exception('Authentication required to submit reviews');
    }

    final url = Uri.parse('$baseUrl/experiencias/');
    
    final body = {
      'ruta_id': rutaId,
      'calificacion': calificacion,
      'texto_experiencia': textoExperiencia,
      'latitud': latitud ?? 0.0,
      'longitud': longitud ?? 0.0,
    };

    var response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer ${auth.token}',
      },
      body: json.encode(body),
    );

    // If token expired (401), try to refresh and retry
    if (response.statusCode == 401) {
      final refreshed = await auth.refreshAccessToken();
      
      if (refreshed) {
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
      } else {
        throw Exception('Session expired. Please log in again.');
      }
    }

    final decoded = json.decode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw Exception('Unexpected response format');
    }

    String message = 'Failed to submit review';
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

  Future<List<Map<String, dynamic>>> fetchExperiencesForRoute(String rutaId) async {
    final url = Uri.parse('$baseUrl/experiencias/?ruta_id=$rutaId');
    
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

    throw Exception('Failed to load reviews');
  }
}
