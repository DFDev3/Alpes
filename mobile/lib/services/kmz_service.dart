import 'dart:io';
import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:xml/xml.dart';

class KmzService {
  // Cache parsed KMZ data to avoid re-parsing
  static KmzData? _cachedData;
  static String? _cachedAssetPath;
  /// Parse a KMZ file from assets (with caching)
  Future<KmzData> parseKmzFromAssets(String assetPath) async {
    // Return cached data if available for same path
    if (_cachedData != null && _cachedAssetPath == assetPath) {
      return _cachedData!;
    }
    
    final bytes = await rootBundle.load(assetPath);
    final data = parseKmzFromBytes(bytes.buffer.asUint8List());
    
    // Cache the parsed data
    _cachedData = data;
    _cachedAssetPath = assetPath;
    
    return data;
  }

  /// Parse a KMZ file from file path
  Future<KmzData> parseKmzFromFile(String filePath) async {
    final file = File(filePath);
    final bytes = await file.readAsBytes();
    return parseKmzFromBytes(bytes);
  }

  /// Parse KMZ from bytes
  KmzData parseKmzFromBytes(List<int> bytes) {
    // KMZ is a ZIP archive containing KML file(s)
    final archive = ZipDecoder().decodeBytes(bytes);
    
    // Find the main KML file (usually doc.kml)
    ArchiveFile? kmlFile;
    for (final file in archive.files) {
      if (file.name.toLowerCase().endsWith('.kml')) {
        kmlFile = file;
        break;
      }
    }

    if (kmlFile == null) {
      throw Exception('No KML file found in KMZ archive');
    }

    // Extract KML content
    final kmlContent = String.fromCharCodes(kmlFile.content as List<int>);
    
    // Parse KML
    return parseKml(kmlContent);
  }

  /// Parse KML XML content
  KmzData parseKml(String kmlContent) {
    final document = XmlDocument.parse(kmlContent);
    final kmzData = KmzData();

    // Find all Placemark elements (including nested ones in Folders)
    final placemarks = document.findAllElements('Placemark');
    
    for (final placemark in placemarks) {
      final name = placemark.findElements('name').firstOrNull?.innerText ?? 'Unnamed';
      final description = placemark.findElements('description').firstOrNull?.innerText ?? '';
      
      // Check for MultiGeometry (contains multiple LineStrings)
      final multiGeometry = placemark.findElements('MultiGeometry').firstOrNull;
      if (multiGeometry != null) {
        // Parse each LineString in MultiGeometry as separate trail
        final lineStrings = multiGeometry.findAllElements('LineString');
        int segmentNum = 1;
        for (final lineString in lineStrings) {
          final coordinates = _parseCoordinates(lineString);
          if (coordinates.isNotEmpty) {
            // Simplify coordinates for better performance
            final simplified = _simplifyCoordinates(coordinates);
            kmzData.trails.add(Trail(
              name: '$name - Segment $segmentNum',
              description: description,
              coordinates: simplified,
            ));
            segmentNum++;
          }
        }
        continue; // Skip other checks for this placemark
      }
      
      // Check if it's a LineString (path/trail)
      final lineString = placemark.findElements('LineString').firstOrNull;
      if (lineString != null) {
        final coordinates = _parseCoordinates(lineString);
        if (coordinates.isNotEmpty) {
          // Simplify coordinates for better performance
          final simplified = _simplifyCoordinates(coordinates);
          kmzData.trails.add(Trail(
            name: name,
            description: description,
            coordinates: simplified,
          ));
        }
        continue; // Skip other checks
      }
      
      // Check if it's a Point (POI) - Skip these for now
      final point = placemark.findElements('Point').firstOrNull;
      if (point != null) {
        final coordinates = _parseCoordinates(point);
        if (coordinates.isNotEmpty) {
          kmzData.pois.add(PointOfInterest(
            name: name,
            description: description,
            coordinate: coordinates.first,
          ));
        }
        continue;
      }

      // Check for Polygon (areas)
      final polygon = placemark.findElements('Polygon').firstOrNull;
      if (polygon != null) {
        final outerBoundary = polygon.findElements('outerBoundaryIs').firstOrNull;
        if (outerBoundary != null) {
          final linearRing = outerBoundary.findElements('LinearRing').firstOrNull;
          if (linearRing != null) {
            final coordinates = _parseCoordinates(linearRing);
            if (coordinates.isNotEmpty) {
              kmzData.polygons.add(PolygonArea(
                name: name,
                description: description,
                coordinates: coordinates,
              ));
            }
          }
        }
      }
    }

    return kmzData;
  }

  /// Simplify coordinates using basic decimation
  /// Reduces point density while maintaining trail shape
  List<LatLng> _simplifyCoordinates(List<LatLng> coords) {
    if (coords.length <= 2) return coords;
    
    // Keep every Nth point for basic simplification
    // For trails with 1000+ points, keep every 3rd point
    final step = coords.length > 1000 ? 3 : (coords.length > 500 ? 2 : 1);
    if (step == 1) return coords;
    
    final simplified = <LatLng>[];
    for (int i = 0; i < coords.length; i += step) {
      simplified.add(coords[i]);
    }
    // Always include the last point
    if (simplified.last != coords.last) {
      simplified.add(coords.last);
    }
    return simplified;
  }

  /// Parse coordinates from KML elements
  List<LatLng> _parseCoordinates(XmlElement element) {
    final coordinatesElement = element.findElements('coordinates').firstOrNull;
    if (coordinatesElement == null) return [];

    final coordText = coordinatesElement.innerText.trim();
    final points = <LatLng>[];

    // Split by whitespace or newlines
    final coordPairs = coordText.split(RegExp(r'\s+'));
    
    for (final pair in coordPairs) {
      if (pair.isEmpty) continue;
      
      // Format: longitude,latitude,altitude (altitude is optional)
      final parts = pair.split(',');
      if (parts.length >= 2) {
        try {
          final lon = double.parse(parts[0]);
          final lat = double.parse(parts[1]);
          points.add(LatLng(lat, lon));
        } catch (e) {
          // Skip invalid coordinates
          continue;
        }
      }
    }

    return points;
  }
}

/// Data structure for parsed KMZ data
class KmzData {
  final List<Trail> trails = [];
  final List<PointOfInterest> pois = [];
  final List<PolygonArea> polygons = [];

  bool get isEmpty => trails.isEmpty && pois.isEmpty && polygons.isEmpty;
  bool get isNotEmpty => !isEmpty;
}

/// Represents a trail/path
class Trail {
  final String name;
  final String description;
  final List<LatLng> coordinates;

  Trail({
    required this.name,
    required this.description,
    required this.coordinates,
  });

  /// Get the center point of the trail
  LatLng get center {
    if (coordinates.isEmpty) return const LatLng(0, 0);
    
    double latSum = 0;
    double lngSum = 0;
    
    for (final coord in coordinates) {
      latSum += coord.latitude;
      lngSum += coord.longitude;
    }
    
    return LatLng(
      latSum / coordinates.length,
      lngSum / coordinates.length,
    );
  }

  /// Calculate trail length in kilometers (approximate)
  double get lengthKm {
    if (coordinates.length < 2) return 0;
    
    const distance = Distance();
    double totalDistance = 0;
    
    for (int i = 0; i < coordinates.length - 1; i++) {
      totalDistance += distance.as(
        LengthUnit.Kilometer,
        coordinates[i],
        coordinates[i + 1],
      );
    }
    
    return totalDistance;
  }
}

/// Represents a Point of Interest
class PointOfInterest {
  final String name;
  final String description;
  final LatLng coordinate;

  PointOfInterest({
    required this.name,
    required this.description,
    required this.coordinate,
  });
}

/// Represents a polygon area
class PolygonArea {
  final String name;
  final String description;
  final List<LatLng> coordinates;

  PolygonArea({
    required this.name,
    required this.description,
    required this.coordinates,
  });
}
