import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ruta.dart';

class RutaService {
  final String baseUrl = "http://127.0.0.1:8000/api/v1";

  Future<List<Ruta>> fetchRutas() async {
    final url = Uri.parse('http://127.0.0.1:8000/api/v1/rutas/');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> rawList = json.decode(response.body);

      return rawList.map((item) => Ruta.fromJson(item)).toList();
    } else {
      throw Exception("Failed to load rutas: ${response.statusCode}");
    }
  }
}
