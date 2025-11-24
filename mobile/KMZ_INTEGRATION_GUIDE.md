# KMZ Trail Integration Guide

## Overview
This guide shows how to integrate KMZ files containing trail paths and points of interest (POIs) into your Flutter map application.

## Step 1: Install Dependencies

Run this command in your mobile directory:
```bash
flutter pub get
```

This will install:
- `archive`: For extracting KMZ (ZIP) files
- `xml`: For parsing KML XML data
- `flutter_map_polylines`: For smooth polyline rendering (optional but recommended)

## Step 2: Add Your KMZ File

### Option A: Add to Assets (Recommended for bundled trails)

1. Create an `assets` folder in your `mobile` directory:
```
mobile/
  assets/
    trails/
      your_trails.kmz
```

2. Update `pubspec.yaml`:
```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/trails/
```

### Option B: Load from File System (For dynamic trails)
You can load KMZ files from device storage or download them from your backend.

## Step 3: Update Your Map Page

Here's how to integrate KMZ data into `map_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/kmz_service.dart';

class _MapPageState extends State<MapPage> {
  final KmzService _kmzService = KmzService();
  KmzData? _kmzData;
  List<Trail> _trails = [];
  List<PointOfInterest> _pois = [];
  
  @override
  void initState() {
    super.initState();
    _loadKmzData();
  }

  Future<void> _loadKmzData() async {
    try {
      // Load from assets
      final kmzData = await _kmzService.parseKmzFromAssets('assets/trails/your_trails.kmz');
      
      setState(() {
        _kmzData = kmzData;
        _trails = kmzData.trails;
        _pois = kmzData.pois;
      });
      
      // Auto-center map on first trail
      if (_trails.isNotEmpty) {
        _mapController.move(_trails.first.center, 13.0);
      }
    } catch (e) {
      print('Error loading KMZ: $e');
    }
  }
}
```

## Step 4: Display Trails on Map

Add polylines to your FlutterMap widget:

```dart
FlutterMap(
  mapController: _mapController,
  options: MapOptions(
    initialCenter: const LatLng(6.732396, -73.096216),
    initialZoom: 13.0,
  ),
  children: [
    TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    ),
    
    // Draw trail polylines
    PolylineLayer(
      polylines: _trails.map((trail) => Polyline(
        points: trail.coordinates,
        strokeWidth: 4.0,
        color: Colors.blue,
        borderStrokeWidth: 2.0,
        borderColor: Colors.white,
      )).toList(),
    ),
    
    // Draw POI markers
    MarkerLayer(
      markers: _pois.map((poi) => Marker(
        point: poi.coordinate,
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _showPoiInfo(poi),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: const Icon(
              Icons.location_on,
              color: Colors.red,
              size: 24,
            ),
          ),
        ),
      )).toList(),
    ),
  ],
)
```

## Step 5: Match KMZ Trails with Backend Routes

If you want to associate KMZ trails with your backend routes, you can match by name:

```dart
Future<void> _matchTrailsWithRoutes() async {
  final routes = await RutaService().fetchRutas();
  
  for (final route in routes) {
    // Find matching trail by name
    final matchingTrail = _trails.firstWhere(
      (trail) => trail.name.toLowerCase().contains(route.nombre.toLowerCase()),
      orElse: () => null,
    );
    
    if (matchingTrail != null) {
      // Store trail coordinates with route
      route.trailCoordinates = matchingTrail.coordinates;
      route.trailPois = _pois.where((poi) => 
        _isPoiNearTrail(poi, matchingTrail)
      ).toList();
    }
  }
}
```

## Step 6: Interactive Trail Selection

Add trail selection when clicking on carousel cards:

```dart
void _selectTrail(int index) {
  if (index < 0 || index >= _trails.length) return;
  
  final trail = _trails[index];
  
  setState(() {
    _selectedTrailIndex = index;
  });
  
  // Zoom to trail bounds
  _fitMapToTrail(trail);
}

void _fitMapToTrail(Trail trail) {
  if (trail.coordinates.isEmpty) return;
  
  // Calculate bounds
  double minLat = trail.coordinates.first.latitude;
  double maxLat = trail.coordinates.first.latitude;
  double minLng = trail.coordinates.first.longitude;
  double maxLng = trail.coordinates.first.longitude;
  
  for (final coord in trail.coordinates) {
    if (coord.latitude < minLat) minLat = coord.latitude;
    if (coord.latitude > maxLat) maxLat = coord.latitude;
    if (coord.longitude < minLng) minLng = coord.longitude;
    if (coord.longitude > maxLng) maxLng = coord.longitude;
  }
  
  // Fit to bounds with padding
  _mapController.fitCamera(
    CameraFit.bounds(
      bounds: LatLngBounds(
        LatLng(minLat, minLng),
        LatLng(maxLat, maxLng),
      ),
      padding: const EdgeInsets.all(50),
    ),
  );
}
```

## Advanced Features

### Color-code trails by difficulty
```dart
Color _getTrailColor(Trail trail) {
  if (trail.description.toLowerCase().contains('easy')) {
    return Colors.green;
  } else if (trail.description.toLowerCase().contains('moderate')) {
    return Colors.orange;
  } else if (trail.description.toLowerCase().contains('hard')) {
    return Colors.red;
  }
  return Colors.blue;
}
```

### Show trail distance
```dart
Text('Distance: ${trail.lengthKm.toStringAsFixed(2)} km')
```

### Filter POIs by type
```dart
List<PointOfInterest> getRestaurantPois() {
  return _pois.where((poi) => 
    poi.description.toLowerCase().contains('restaurant') ||
    poi.name.toLowerCase().contains('restaurant')
  ).toList();
}
```

## Troubleshooting

### KMZ file not loading
- Verify the file path is correct
- Check that the file is a valid KMZ (ZIP containing KML)
- Ensure assets are declared in pubspec.yaml

### Coordinates not displaying correctly
- KML uses longitude, latitude order (we handle this in the parser)
- Check coordinate system (should be WGS84)

### Performance issues with large trails
- Consider simplifying polylines using Douglas-Peucker algorithm
- Load trails on-demand based on map viewport
- Use clustering for many POIs

## Example KML Structure

Your KMZ file should contain KML like this:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<kml xmlns="http://www.opengis.net/kml/2.2">
  <Document>
    <name>Trail Data</name>
    
    <!-- Trail Path -->
    <Placemark>
      <name>Mountain Trail</name>
      <description>Moderate difficulty, scenic views</description>
      <LineString>
        <coordinates>
          -73.096216,6.732396,0
          -73.096300,6.732500,0
          -73.096400,6.732600,0
        </coordinates>
      </LineString>
    </Placemark>
    
    <!-- Point of Interest -->
    <Placemark>
      <name>Viewpoint</name>
      <description>Amazing mountain views</description>
      <Point>
        <coordinates>-73.096300,6.732500,0</coordinates>
      </Point>
    </Placemark>
  </Document>
</kml>
```
