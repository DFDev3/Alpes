import 'package:flutter/material.dart';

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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

  final List<Trail> mockTrails = [
    Trail(
      id: '1',
      name: {'en': 'Eagle Trail', 'es': 'Sendero del Águila', 'fr': 'Sentier de l’Aigle'},
      description: {
        'en': 'A scenic route through the mountains',
        'es': 'Una ruta escénica por las montañas',
        'fr': 'Un itinéraire pittoresque à travers les montagnes'
      },
      difficulty: 'medium',
      imageUrl: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470',
      distance: 5.2,
      duration: 2.0,
      elevation: 350,
    ),
    Trail(
      id: '2',
      name: {'en': 'River Path', 'es': 'Camino del Río', 'fr': 'Chemin de la Rivière'},
      description: {
        'en': 'Easy riverside walking route',
        'es': 'Ruta fácil junto al río',
        'fr': 'Parcours facile le long de la rivière'
      },
      difficulty: 'easy',
      imageUrl: 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee',
      distance: 3.1,
      duration: 1.2,
      elevation: 120,
    ),
  ];

  List<Trail> get filteredTrails {
    return mockTrails
        .where((trail) =>
            trail.name['en']!.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return Colors.green.shade100;
      case 'medium':
        return Colors.yellow.shade100;
      case 'hard':
        return Colors.red.shade100;
      default:
        return Colors.grey.shade100;
    }
  }

  void _openGeneralMap() {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('General map opened')));
  }

  void _openServices() {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Services directory opened')));
  }

  void _selectTrail(Trail trail) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Selected: ${trail.name['en']}')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Color(0xFFE3F2FD)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child:
                              const Icon(Icons.terrain, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('Destino Chicamocha',
                                style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green)),
                            Text('Welcome, Demo User',
                                style: TextStyle(color: Colors.green)),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.person, color: Colors.green, size: 28),
                      onPressed: () {
                        Navigator.pushNamed(context, '/profile');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profile tapped')),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Search
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search trails...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    setState(() => searchQuery = value);
                  },
                ),
                const SizedBox(height: 16),

                // Quick actions
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _openGeneralMap,
                        icon: const Icon(Icons.map, color: Colors.blue),
                        label: const Text('General Map'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          side: const BorderSide(color: Colors.blue),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _openServices,
                        icon: const Icon(Icons.phone, color: Colors.green),
                        label: const Text('Services'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          side: const BorderSide(color: Colors.green),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Trails
                const Text(
                  'Available Trails',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

                Column(
                  children: filteredTrails.map((trail) {
                    return GestureDetector(
                      onTap: () => _selectTrail(trail),
                      child: Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(16),
                                    topRight: Radius.circular(16),
                                  ),
                                  child: Image.network(
                                    trail.imageUrl,
                                    width: double.infinity,
                                    height: 180,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  right: 12,
                                  top: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _difficultyColor(trail.difficulty),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: Colors.black12, width: 1),
                                    ),
                                    child: Text(
                                      trail.difficulty.toUpperCase(),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(trail.name['en']!,
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text(trail.description['en']!,
                                      style:
                                          const TextStyle(color: Colors.black54)),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.trending_up,
                                              size: 16, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text('${trail.distance} km'),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          const Icon(Icons.timer,
                                              size: 16, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text('${trail.duration} h'),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          const Icon(Icons.terrain,
                                              size: 16, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text('${trail.elevation} m'),
                                        ],
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
