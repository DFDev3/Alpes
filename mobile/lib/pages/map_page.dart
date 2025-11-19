import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();
  double _currentZoom = 14.0;

  // Toggle states
  bool _showTiendas = true;
  bool _showObstaculos = true;
  bool _showZonasInteres = true;
  bool _showMapaCalor = false;

  // Datos dummy - Tiendas
  final List<MapPoint> _tiendas = [
    MapPoint(
      latLng: const LatLng(-33.4372, -70.6506),
      nombre: 'Tienda Central',
      tipo: 'store',
    ),
    MapPoint(
      latLng: const LatLng(-33.4400, -70.6550),
      nombre: 'Ferretería Norte',
      tipo: 'store',
    ),
    MapPoint(
      latLng: const LatLng(-33.4350, -70.6450),
      nombre: 'Almacén Sur',
      tipo: 'store',
    ),
  ];

  // Datos dummy - Obstáculos/Reportes
  final List<MapPoint> _obstaculos = [
    MapPoint(
      latLng: const LatLng(-33.4380, -70.6520),
      nombre: 'Árbol caído',
      tipo: 'obstacle',
    ),
    MapPoint(
      latLng: const LatLng(-33.4390, -70.6490),
      nombre: 'Camino bloqueado',
      tipo: 'obstacle',
    ),
  ];

  // Datos dummy - Zonas de interés (polígonos)
  final List<ZonaInteres> _zonasInteres = [
    ZonaInteres(
      nombre: 'Zona de camping',
      puntos: [
        const LatLng(-33.4360, -70.6500),
        const LatLng(-33.4360, -70.6480),
        const LatLng(-33.4380, -70.6480),
        const LatLng(-33.4380, -70.6500),
      ],
      color: Colors.green,
    ),
    ZonaInteres(
      nombre: 'Área restringida',
      puntos: [
        const LatLng(-33.4320, -70.6530),
        const LatLng(-33.4320, -70.6510),
        const LatLng(-33.4340, -70.6510),
        const LatLng(-33.4340, -70.6530),
      ],
      color: Colors.red,
    ),
  ];

  // Datos dummy - Mapa de calor (puntos de conexión)
  final List<HeatPoint> _heatPoints = [
    HeatPoint(latLng: const LatLng(-33.4372, -70.6506), intensity: 0.9),
    HeatPoint(latLng: const LatLng(-33.4375, -70.6510), intensity: 0.8),
    HeatPoint(latLng: const LatLng(-33.4370, -70.6500), intensity: 0.7),
    HeatPoint(latLng: const LatLng(-33.4390, -70.6530), intensity: 0.6),
    HeatPoint(latLng: const LatLng(-33.4350, -70.6470), intensity: 0.5),
    HeatPoint(latLng: const LatLng(-33.4360, -70.6490), intensity: 0.4),
  ];

  // Helper para escalar marcadores
  double _getScaledSize(double baseSize) {
    // Escala baseada en zoom 14.0
    // Si zoom aumenta en 1, el tamaño se duplica
    return baseSize * pow(2, _currentZoom - 14.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa General'),
        actions: [
          IconButton(
            icon: const Icon(Icons.layers),
            onPressed: _showLayerMenu,
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(-33.4372, -70.6506),
              initialZoom: 14.0,
              onPositionChanged: (camera, hasGesture) {
                setState(() {
                  _currentZoom = camera.zoom;
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.alpes',
              ),
              
              // Capa de Zonas de Interés (Polígonos)
              if (_showZonasInteres)
                PolygonLayer(
                  polygons: _zonasInteres
                      .map<Polygon>((zona) => Polygon(
                            points: zona.puntos,
                            color: zona.color.withOpacity(0.3),
                            borderColor: zona.color,
                            borderStrokeWidth: 2,
                          ))
                      .toList(),
                ),

              // Capa de Mapa de Calor (simulado con círculos)
              if (_showMapaCalor)
                CircleLayer(
                  circles: _heatPoints
                      .map((point) => CircleMarker(
                            point: point.latLng,
                            radius: _getScaledSize(50 * point.intensity),
                            color: Colors.blue.withOpacity(point.intensity * 0.5),
                            borderColor: Colors.blue.withOpacity(point.intensity * 0.8),
                            borderStrokeWidth: 2,
                          ))
                      .toList(),
                ),

              // Capa de Marcadores (Tiendas y Obstáculos)
              MarkerLayer(
                markers: [
                  // Tiendas
                  if (_showTiendas)
                    ..._tiendas.map((tienda) {
                      final size = _getScaledSize(40);
                      return Marker(
                          point: tienda.latLng,
                          width: size,
                          height: size,
                          child: GestureDetector(
                            onTap: () => _showPointInfo(tienda),
                            child: Icon(
                              Icons.store,
                              color: Colors.blue,
                              size: size, // Icono también escala
                            ),
                          ),
                        );
                    }),
                  
                  // Obstáculos
                  if (_showObstaculos)
                    ..._obstaculos.map((obstaculo) {
                      final size = _getScaledSize(40);
                      return Marker(
                          point: obstaculo.latLng,
                          width: size,
                          height: size,
                          child: GestureDetector(
                            onTap: () => _showPointInfo(obstaculo),
                            child: Icon(
                              Icons.warning,
                              color: Colors.orange,
                              size: size, // Icono también escala
                            ),
                          ),
                        );
                    }),
                ],
              ),

              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () {},
                  ),
                ],
              ),
            ],
          ),

          // Panel de toggles flotante
          Positioned(
            top: 16,
            right: 16,
            child: _buildTogglePanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildTogglePanel() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Capas',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          _buildToggleItem(
            'Tiendas',
            Icons.store,
            Colors.blue,
            _showTiendas,
            (value) => setState(() => _showTiendas = value),
          ),
          _buildToggleItem(
            'Obstáculos',
            Icons.warning,
            Colors.orange,
            _showObstaculos,
            (value) => setState(() => _showObstaculos = value),
          ),
          _buildToggleItem(
            'Zonas de Interés',
            Icons.landscape,
            Colors.green,
            _showZonasInteres,
            (value) => setState(() => _showZonasInteres = value),
          ),
          _buildToggleItem(
            'Mapa de Calor',
            Icons.signal_cellular_alt,
            Colors.purple,
            _showMapaCalor,
            (value) => setState(() => _showMapaCalor = value),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem(
    String label,
    IconData icon,
    Color color,
    bool value,
    Function(bool) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          SizedBox(
            height: 24,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showLayerMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Capas del Mapa',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Tiendas'),
              secondary: const Icon(Icons.store, color: Colors.blue),
              value: _showTiendas,
              onChanged: (value) => setState(() => _showTiendas = value),
            ),
            SwitchListTile(
              title: const Text('Obstáculos'),
              secondary: const Icon(Icons.warning, color: Colors.orange),
              value: _showObstaculos,
              onChanged: (value) => setState(() => _showObstaculos = value),
            ),
            SwitchListTile(
              title: const Text('Zonas de Interés'),
              secondary: const Icon(Icons.landscape, color: Colors.green),
              value: _showZonasInteres,
              onChanged: (value) => setState(() => _showZonasInteres = value),
            ),
            SwitchListTile(
              title: const Text('Mapa de Calor - Conexión'),
              secondary: const Icon(Icons.signal_cellular_alt, color: Colors.purple),
              value: _showMapaCalor,
              onChanged: (value) => setState(() => _showMapaCalor = value),
            ),
          ],
        ),
      ),
    );
  }

  void _showPointInfo(MapPoint point) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(point.nombre),
        content: Text(
          point.tipo == 'store' 
            ? 'Tienda cercana disponible' 
            : 'Reporte de obstáculo',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

// Modelos de datos
class MapPoint {
  final LatLng latLng;
  final String nombre;
  final String tipo;

  MapPoint({
    required this.latLng,
    required this.nombre,
    required this.tipo,
  });
}

class ZonaInteres {
  final String nombre;
  final List<LatLng> puntos;
  final Color color;

  ZonaInteres({
    required this.nombre,
    required this.puntos,
    required this.color,
  });
}

class HeatPoint {
  final LatLng latLng;
  final double intensity; // 0.0 a 1.0

  HeatPoint({
    required this.latLng,
    required this.intensity,
  });
}
