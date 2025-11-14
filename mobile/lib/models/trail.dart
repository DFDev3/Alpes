// ---------------------------------------------------
// Models
// ---------------------------------------------------
class Trail {
  final String id;
  final Map<String, String> name;
  final Map<String, String> description;
  final String difficulty;
  final String imageUrl;
  final double distance;
  final double duration;
  final double elevation;

  Trail({
    required this.id,
    required this.name,
    required this.description,
    required this.difficulty,
    required this.imageUrl,
    required this.distance,
    required this.duration,
    required this.elevation,
  });

}

class MapScreenArguments {
  final String language;
  final Trail trail;

  MapScreenArguments({
    required this.language,
    required this.trail,
  });
}

// ---------------------------------------------------
// Mock Data
// ---------------------------------------------------

Trail getMockTrail() {
  return Trail(
    id: "trail_001",
    name: {
      "en": "Eagle Summit Trail",
      "es": "Sendero Cumbre del Águila",
      "fr": "Sentier du Sommet de l'Aigle",
    },
    description: {
      "en": "A scenic trail with mountain viewpoints.",
      "es": "Un sendero escénico con miradores de montaña.",
      "fr": "Un sentier pittoresque avec des points de vue.",
    },
    imageUrl: "https://example.com/images/eagle_summit.jpg",
    difficulty: "medium",
    distance: 5.8,
    duration: 2.7,
    elevation: 420,
  );
}