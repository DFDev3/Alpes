// ---------------------------------------------------
// Models
// ---------------------------------------------------

class Ruta {
  final String rutaId;
  final String nombre;
  final String dificultad;
  final double distanciaKm;
  final double duracionHoras;
  final String imagenPortadaUrl;
  final List<List<double>>? trailCoordinates;

  Ruta({
    required this.rutaId,
    required this.nombre,
    required this.dificultad,
    required this.distanciaKm,
    required this.duracionHoras,
    required this.imagenPortadaUrl,
    this.trailCoordinates,
  });

  factory Ruta.fromJson(Map<String, dynamic> json) {
    String resolveNombre(dynamic value) {
      if (value is String && value.isNotEmpty) return value;
      if (value is Map) {
        final es = value['es'];
        if (es is String && es.isNotEmpty) return es;
        // fallback to any first string value
        final first = value.values.cast().firstWhere(
          (v) => v is String && v.isNotEmpty,
          orElse: () => '',
        );
        return first is String ? first : '';
      }
      return '';
    }

    String resolveDificultad(dynamic value) {
      if (value is String && value.isNotEmpty) return value;
      if (value is Map) {
        final es = value['es'];
        if (es is String && es.isNotEmpty) return es;
        final first = value.values.cast().firstWhere(
          (v) => v is String && v.isNotEmpty,
          orElse: () => '',
        );
        return first is String ? first : '';
      }
      return '';
    }

    return Ruta(
      rutaId: (json['ruta_id'] ?? json['id']).toString(),
      nombre: resolveNombre(json['nombre'] ?? json['nombre_i18n']),
      dificultad: resolveDificultad(json['dificultad'] ?? json['dificultad_i18n']),
      distanciaKm: (json['distancia_km'] as num).toDouble(),
      duracionHoras: (json['duracion_horas'] as num).toDouble(),
      imagenPortadaUrl: (json['imagen_portada_url'] ?? '').toString(),
      trailCoordinates: json['trail_coordinates'] != null
          ? (json['trail_coordinates'] as List)
              .map((coord) => (coord as List).map((c) => (c as num).toDouble()).toList())
              .toList()
          : null,
    );
  }
}
// ---------------------------------------------------

class MapScreenArguments {
  final String language;
  final Ruta ruta;

  MapScreenArguments({
    required this.language,
    required this.ruta,
  });
}

// ---------------------------------------------------

class RutaResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Ruta> results;

  RutaResponse({
    required this.count,
    required this.next,
    required this.previous,
    required this.results,
  });

  factory RutaResponse.fromJson(Map<String, dynamic> json) {
    return RutaResponse(
      count: json["count"],
      next: json["next"],
      previous: json["previous"],
      results: (json["results"] as List)
          .map((item) => Ruta.fromJson(item))
          .toList(),
    );
  }
}

