import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ruta.dart';

class RutaService {
  final String baseUrl = "http://127.0.0.1:8000/api/v1";

  Future<List<Ruta>> fetchRutas() async {
    final url = Uri.parse('$baseUrl/rutas/');
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception("Failed to load rutas: ${response.statusCode}");
    }

    final dynamic decoded = json.decode(response.body);

    // The API may return:
    // 1) A list of rutas: [ {..}, {..} ]
    // 2) A nested list: [ [ {..}, {..} ] ]  (as per provided sample)
    // 3) A paginated object with results: { count, next, previous, results: [..] }
    List<dynamic> items;
    if (decoded is List) {
      if (decoded.isNotEmpty && decoded.first is List) {
        items = List<dynamic>.from(decoded.first as List);
      } else {
        items = List<dynamic>.from(decoded);
      }
    } else if (decoded is Map<String, dynamic> && decoded['results'] is List) {
      items = List<dynamic>.from(decoded['results'] as List);
    } else {
      throw Exception('Unexpected rutas response shape');
    }

    return items
        .map((item) => Ruta.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<Map<String, dynamic>> fetchRutaDetail(String rutaId) async {
    final url = Uri.parse('$baseUrl/rutas/$rutaId/');
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception("Failed to load ruta detail: ${response.statusCode}");
    }

    final decoded = json.decode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw Exception('Unexpected ruta detail response shape');
  }
}
