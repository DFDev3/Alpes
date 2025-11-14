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

  Ruta({
    required this.rutaId,
    required this.nombre,
    required this.dificultad,
    required this.distanciaKm,
    required this.duracionHoras,
    required this.imagenPortadaUrl,
  });

  factory Ruta.fromJson(Map<String, dynamic> json) {
    return Ruta(
      rutaId: json['ruta_id'],
      nombre: json['nombre'],
      dificultad: json['dificultad'],
      distanciaKm: (json['distancia_km'] as num).toDouble(),
      duracionHoras: (json['duracion_horas'] as num).toDouble(),
      imagenPortadaUrl: json['imagen_portada_url'],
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

