import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/ruta.dart';
import '../services/ruta_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/language_selector.dart';
import '../providers/language_provider.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();
  final PageController _carouselController = PageController(
    viewportFraction: 0.85,
    initialPage: 10000, // Start at a large number for infinite scrolling
  );
  final TextEditingController _searchController = TextEditingController();
  
  List<Ruta> _rutas = [];
  List<Ruta> _filteredRutas = [];
  bool _loading = true;
  int _selectedRouteIndex = -1; // -1 = welcome card, 0+ = route index
  String _searchQuery = '';

  // Trail display
  bool _showTrailPaths = true;

  // Toggle states for layers
  bool _showStores = true;
  bool _showAlerts = true;
  bool _showPOIs = true;

  // Dummy data - Stores
  final List<MapPoint> _stores = [
    MapPoint(
      latLng: const LatLng(-33.4372, -70.6506),
      name: 'Mountain Store',
      type: 'store',
    ),
    MapPoint(
      latLng: const LatLng(-33.4400, -70.6550),
      name: 'Outdoor Gear',
      type: 'store',
    ),
    MapPoint(
      latLng: const LatLng(-33.4350, -70.6450),
      name: 'Trail Supply',
      type: 'store',
    ),
  ];

  // Dummy data - Alerts
  final List<MapPoint> _alerts = [
    MapPoint(
      latLng: const LatLng(-33.4380, -70.6520),
      name: 'Fallen Tree',
      type: 'alert',
    ),
    MapPoint(
      latLng: const LatLng(-33.4390, -70.6490),
      name: 'Blocked Path',
      type: 'alert',
    ),
  ];

  // Dummy data - Points of Interest
  final List<MapPoint> _pois = [
    MapPoint(
      latLng: const LatLng(-33.4360, -70.6500),
      name: 'Viewpoint',
      type: 'poi',
    ),
    MapPoint(
      latLng: const LatLng(-33.4340, -70.6520),
      name: 'Rest Area',
      type: 'poi',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadRoutes();
    _centerMapOnFirstRoute();
  }

  void _centerMapOnFirstRoute() {
    if (_filteredRutas.isNotEmpty && _filteredRutas.first.trailCoordinates != null) {
      final coords = _filteredRutas.first.trailCoordinates!;
      if (coords.isNotEmpty) {
        final center = LatLng(coords.first[0], coords.first[1]);
        _mapController.move(center, 13.0);
      }
    }
  }

  @override
  void dispose() {
    _carouselController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRoutes() async {
    try {
      final routes = await RutaService().fetchRutas();
      setState(() {
        _rutas = routes;
        _filteredRutas = routes;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load routes: $e')),
        );
      }
    }
  }

  void _filterRoutes(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredRutas = _rutas;
      } else {
        _filteredRutas = _rutas.where((ruta) {
          return ruta.nombre.toLowerCase().contains(query.toLowerCase()) ||
                 ruta.dificultad.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
      _selectedRouteIndex = -1; // Reset to welcome card
      _carouselController.jumpToPage(10000); // Reset to middle position for infinite scroll
    });
  }

  void _onCarouselPageChanged(int index) {
    final totalItems = _filteredRutas.length + 1; // +1 for welcome card
    final actualIndex = index % totalItems;
    
    setState(() {
      _selectedRouteIndex = actualIndex - 1; // -1 for welcome card
    });

    // Navigate map based on selection
    if (_selectedRouteIndex == -1) {
      // Welcome card: show general area with all trails
      _mapController.move(const LatLng(6.732396, -73.096216), 13.0);
    } else if (_selectedRouteIndex >= 0 && _selectedRouteIndex < _filteredRutas.length) {
      final selectedRoute = _filteredRutas[_selectedRouteIndex];
      if (selectedRoute.trailCoordinates != null && selectedRoute.trailCoordinates!.isNotEmpty) {
        final coords = selectedRoute.trailCoordinates!;
        final center = LatLng(coords.first[0], coords.first[1]);
        _mapController.move(center, 15.0);
      } else {
        // No trail for this route, use default zoom
        _mapController.move(const LatLng(6.732396, -73.096216), 15.0);
      }
    }
  }

  Color _getTrailColorForRoute(Ruta ruta, {bool isSelected = false}) {
    final dificultad = ruta.dificultad.toLowerCase();
    
    Color baseColor;
    if (dificultad.contains('fácil') || dificultad.contains('facil') || dificultad.contains('easy')) {
      baseColor = Colors.green;
    } else if (dificultad.contains('moderado') || dificultad.contains('moderate')) {
      baseColor = Colors.orange;
    } else if (dificultad.contains('difícil') || dificultad.contains('dificil') || dificultad.contains('hard')) {
      baseColor = Colors.red;
    } else {
      baseColor = const Color.fromARGB(255, 116, 56, 22);
    }
    
    // If selected, use a brighter/more saturated version of the color
    if (isSelected) {
      if (baseColor == Colors.green) return const Color(0xFF10B981);
      if (baseColor == Colors.orange) return const Color(0xFFFF8C00);
      if (baseColor == Colors.red) return const Color(0xFFDC2626);
      return baseColor;
    }
    
    return baseColor;
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final currentLanguage = languageProvider.currentLanguage;
    
    // Translate search placeholder
    final searchPlaceholder = {
      'es': 'Buscar senderos...',
      'en': 'Search trails...',
      'fr': 'Rechercher des sentiers...',
    }[currentLanguage] ?? 'Search trails...';
    
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/'),
      body: Builder(
        builder: (context) => Stack(
          children: [
            // Map
            FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(6.732396, -73.096216),
              initialZoom: 13.0,
              minZoom: 3.0,
              maxZoom: 18.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.alpes',
              ),

              // Trail Polylines from API
              if (_showTrailPaths)
                PolylineLayer(
                  polylines: _filteredRutas.asMap().entries.where((entry) {
                    final index = entry.key;
                    final ruta = entry.value;
                    
                    // Only show routes with trail coordinates
                    if (ruta.trailCoordinates == null) return false;
                    
                    // On welcome card: show all trails
                    if (_selectedRouteIndex == -1) return true;
                    
                    // Show only selected route's trail
                    return index == _selectedRouteIndex;
                  }).map((entry) {
                    final index = entry.key;
                    final ruta = entry.value;
                    final coords = ruta.trailCoordinates!
                        .map((coord) => LatLng(coord[0], coord[1]))
                        .toList();
                    
                    final isSelected = index == _selectedRouteIndex;
                    
                    return Polyline(
                      points: coords,
                      strokeWidth: isSelected ? 5.0 : 3.5,
                      color: _getTrailColorForRoute(ruta, isSelected: isSelected),
                      borderStrokeWidth: isSelected ? 2.0 : 1.0,
                      borderColor: Colors.white,
                    );
                  }).toList(),
                ),

              // Markers Layer
              MarkerLayer(
                markers: [
                  // Stores
                  if (_showStores)
                    ..._stores.map((store) => Marker(
                          point: store.latLng,
                          width: 40,
                          height: 40,
                          child: GestureDetector(
                            onTap: () => _showPointInfo(store),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.shopping_bag_outlined,
                                color: Color(0xFF3B82F6),
                                size: 20,
                              ),
                            ),
                          ),
                        )),

                  // Alerts
                  if (_showAlerts)
                    ..._alerts.map((alert) => Marker(
                          point: alert.latLng,
                          width: 40,
                          height: 40,
                          child: GestureDetector(
                            onTap: () => _showPointInfo(alert),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.warning_amber_outlined,
                                color: Color(0xFFF59E0B),
                                size: 20,
                              ),
                            ),
                          ),
                        )),

                  // POIs
                  if (_showPOIs)
                    ..._pois.map((poi) => Marker(
                          point: poi.latLng,
                          width: 40,
                          height: 40,
                          child: GestureDetector(
                            onTap: () => _showPointInfo(poi),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.location_on_outlined,
                                color: Color(0xFF10B981),
                                size: 20,
                              ),
                            ),
                          ),
                        )),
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

          // Top layer toggle
          Positioned(
            top: 120,
            right: 16,
            child: _buildLayerToggle(),
          ),

          // Trail paths toggle
          Positioned(
            top: 272,
            right: 16,
            child: _buildTrailToggle(),
          ),

          // Language selector (top right, aligned with Alpes title)
          Positioned(
            top: 8,
            right: 16,
            child: const LanguageSelector(),
          ),

          // App branding
          Positioned(
            top: 8,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, color: Color(0xFF10B981)),
                    onPressed: () {
                      Scaffold.of(context).openDrawer();
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.terrain,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Alpes',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10B981),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Search bar
          Positioned(
            top: 62,
            left: 16,
            right: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: searchPlaceholder,
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            _filterRoutes('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onChanged: _filterRoutes,
              ),
            ),
          ),

          // Bottom carousel
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildRouteCarousel(),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildLayerToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildLayerButton(
            Icons.shopping_bag_outlined,
            const Color(0xFF3B82F6),
            _showStores,
            () => setState(() => _showStores = !_showStores),
          ),
          const Divider(height: 1),
          _buildLayerButton(
            Icons.warning_amber_outlined,
            const Color(0xFFF59E0B),
            _showAlerts,
            () => setState(() => _showAlerts = !_showAlerts),
          ),
          const Divider(height: 1),
          _buildLayerButton(
            Icons.location_on_outlined,
            const Color(0xFF10B981),
            _showPOIs,
            () => setState(() => _showPOIs = !_showPOIs),
          ),
        ],
      ),
    );
  }

  Widget _buildLayerButton(
    IconData icon,
    Color color,
    bool isActive,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        child: Icon(
          icon,
          color: isActive ? color : Colors.grey.shade400,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildTrailToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => setState(() => _showTrailPaths = !_showTrailPaths),
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          child: Icon(
            Icons.route,
            color: _showTrailPaths 
              ? const Color(0xFF10B981) 
              : Colors.grey.shade400,
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildRouteCarousel() {
    if (_loading) {
      return Container(
        height: 200,
        color: Colors.white,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_filteredRutas.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
              const SizedBox(height: 8),
              Text(
                _searchQuery.isEmpty ? 'No routes available' : 'No routes found',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: Stack(
        children: [
          PageView.builder(
            controller: _carouselController,
            physics: const BouncingScrollPhysics(),
            onPageChanged: _onCarouselPageChanged,
            itemCount: 20000, // Large number for infinite scrolling effect
            itemBuilder: (context, index) {
              final languageProvider = Provider.of<LanguageProvider>(context);
              final currentLanguage = languageProvider.currentLanguage;
              
              final totalItems = _filteredRutas.length + 1;
              final actualIndex = index % totalItems;
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: actualIndex == 0 
                  ? _buildWelcomeCard()
                  : _buildRouteCard(_filteredRutas[actualIndex - 1], actualIndex - 1, currentLanguage),
              );
            },
          ),
          // Left arrow
          Positioned(
              left: 8,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: IconButton(
                    onPressed: () {
                      _carouselController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Color(0xFF10B981),
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
          // Right arrow
          Positioned(
              right: 8,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: IconButton(
                    onPressed: () {
                      _carouselController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    icon: const Icon(
                      Icons.arrow_forward_ios,
                      color: Color(0xFF10B981),
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard() {
    final isSelected = _selectedRouteIndex == -1;
    
    return AnimatedScale(
      scale: isSelected ? 1.0 : 0.9,
      duration: const Duration(milliseconds: 300),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF10B981),
              Color(0xFF059669),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Pattern overlay
              Positioned.fill(
                child: Opacity(
                  opacity: 0.1,
                  child: Container(
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(
                          'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=800',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.map_outlined,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'General Map',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Browse all trails and points of interest',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.95),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.swipe_right,
                          color: Colors.white70,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Swipe to explore routes',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.8),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRouteCard(Ruta ruta, int index, String currentLanguage) {
    final isSelected = index == _selectedRouteIndex;
    final languageProvider = Provider.of<LanguageProvider>(context);
    final currentLanguage = languageProvider.currentLanguage;
    
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/rutas/${ruta.rutaId}',
          arguments: MapScreenArguments(
            language: currentLanguage,
            ruta: ruta,
          ),
        );
      },
      child: AnimatedScale(
        scale: isSelected ? 1.0 : 0.9,
        duration: const Duration(milliseconds: 300),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // Banner image
                Positioned.fill(
                  child: ruta.imagenPortadaUrl.isNotEmpty
                      ? Image.network(
                          ruta.imagenPortadaUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.grey.shade800,
                            child: const Icon(
                              Icons.terrain,
                              size: 60,
                              color: Colors.white54,
                            ),
                          ),
                        )
                      : Container(
                          color: Colors.grey.shade800,
                          child: const Icon(
                            Icons.terrain,
                            size: 60,
                            color: Colors.white54,
                          ),
                        ),
                ),
                // Gradient overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                  ),
                ),
                // Route info
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ruta.getNombre(currentLanguage),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black54,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getDifficultyIcon(ruta.getDificultad(currentLanguage)),
                                  size: 12,
                                  color: Colors.black87,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  ruta.getDificultad(currentLanguage),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.straighten_outlined,
                                  size: 12,
                                  color: Colors.black87,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${ruta.distanciaKm.toStringAsFixed(1)} km',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.schedule_outlined,
                                  size: 12,
                                  color: Colors.black87,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${ruta.duracionHoras.toStringAsFixed(1)}h',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getDifficultyIcon(String difficulty) {
    final d = difficulty.toLowerCase();
    if (d.contains('easy') || d.contains('facil')) return Icons.check_circle_outline;
    if (d.contains('moderate') || d.contains('moderad')) return Icons.remove_circle_outline;
    if (d.contains('hard') || d.contains('dificil')) return Icons.warning_amber_outlined;
    return Icons.info_outline;
  }

  void _showPointInfo(MapPoint point) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              _getPointIcon(point.type),
              color: _getPointColor(point.type),
              size: 24,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(point.name)),
          ],
        ),
        content: Text(_getPointDescription(point.type)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  IconData _getPointIcon(String type) {
    switch (type) {
      case 'store':
        return Icons.shopping_bag_outlined;
      case 'alert':
        return Icons.warning_amber_outlined;
      case 'poi':
        return Icons.location_on_outlined;
      default:
        return Icons.place_outlined;
    }
  }

  Color _getPointColor(String type) {
    switch (type) {
      case 'store':
        return const Color(0xFF3B82F6);
      case 'alert':
        return const Color(0xFFF59E0B);
      case 'poi':
        return const Color(0xFF10B981);
      default:
        return Colors.grey;
    }
  }

  String _getPointDescription(String type) {
    switch (type) {
      case 'store':
        return 'Outdoor store with hiking gear and supplies.';
      case 'alert':
        return 'Caution: reported hazard or obstacle on trail.';
      case 'poi':
        return 'Point of interest worth visiting.';
      default:
        return 'Location marker.';
    }
  }
}

// Models
class MapPoint {
  final LatLng latLng;
  final String name;
  final String type;

  MapPoint({
    required this.latLng,
    required this.name,
    required this.type,
  });
}
