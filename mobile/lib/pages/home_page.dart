import 'package:flutter/material.dart';
import '../models/ruta.dart';
import '../services/ruta_service.dart';
import 'map_page.dart';



class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Ruta>> futureRutas;
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

    void initState() {
    super.initState();
    futureRutas = _loadRutas();
  }

  Future<List<Ruta>> _loadRutas() async {
    return RutaService().fetchRutas();
  }


  Color _difficultyColor(String difficulty) {
    String norm = difficulty.toLowerCase();
    norm = norm
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u');
    if (norm.contains('facil') || norm.contains('easy')) {
      return Colors.green.shade100;
    }
    if (norm.contains('moderad') || norm.contains('moderate') || norm.contains('medium')) {
      return Colors.yellow.shade100;
    }
    if (norm.contains('dificil') || norm.contains('hard')) {
      return Colors.red.shade100;
    }
    return Colors.grey.shade100;
  }

  void _openGeneralMap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MapPage()),
    );
  }

  void _openServices() {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Services directory opened')));
  }

  // Removed unused _selectTrail to avoid lint errors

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
              // ---------------------------------------
              // Header
              // ---------------------------------------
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
                        child: const Icon(Icons.terrain,
                            color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Destino Chicamocha',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          Text('Welcome, Demo User',
                              style: TextStyle(color: Colors.green)),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.person,
                        color: Colors.green, size: 28),
                    onPressed: () {
                      Navigator.pushNamed(context, '/profile');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ---------------------------------------
              // Search
              // ---------------------------------------
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search trails...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (value) {
                  setState(() => searchQuery = value);
                },
              ),
              const SizedBox(height: 16),

              // ---------------------------------------
              // Quick Actions
              // ---------------------------------------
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

              // ---------------------------------------
              // Available Trails (API Only)
              // ---------------------------------------
              const Text(
                'Available Trails',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              FutureBuilder<List<Ruta>>(
                future: futureRutas,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Text("Error loading trails: ${snapshot.error}"),
                    );
                  }

                  final rutas = snapshot.data ?? [];

                  // Apply search
                  final visible = rutas.where((r) {
                    return r.nombre
                        .toLowerCase()
                        .contains(searchQuery.toLowerCase());
                  }).toList();

                  if (visible.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text(
                          'No trails found.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    );
                  }

                  // ---------------------------------------
                  // Render Cards (API ONLY)
                  // ---------------------------------------
                  return Column(
                    children: visible.map((ruta) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/rutas/${ruta.rutaId}',
                            arguments: MapScreenArguments(
                              language: 'en',
                              ruta: ruta,
                            ),
                          );
                        },
                        child: Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Image
                              ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(16),
                                ),
                                child: ruta.imagenPortadaUrl.isNotEmpty
                                    ? Image.network(
                                        ruta.imagenPortadaUrl,
                                        width: double.infinity,
                                        height: 180,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        height: 180,
                                        width: double.infinity,
                                        color: Colors.grey[300],
                                        alignment: Alignment.center,
                                        child:
                                            const Icon(Icons.image, size: 48),
                                      ),
                              ),

                              // Card content
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ruta.nombre,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(Icons.trending_up,
                                                size: 16, color: Colors.grey),
                                            const SizedBox(width: 4),
                                            Text('${ruta.distanciaKm} km'),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            const Icon(Icons.timer,
                                                size: 16, color: Colors.grey),
                                            const SizedBox(width: 4),
                                            Text('${ruta.duracionHoras} h'),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    // Difficulty chip
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _difficultyColor(ruta.dificultad),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        ruta.dificultad,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

}
