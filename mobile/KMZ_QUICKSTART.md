# Quick Start: KMZ Trail Integration

## What You Have

I've created a complete KMZ/KML parsing system for your Flutter app:

1. **`kmz_service.dart`** - Service to parse KMZ files and extract trail paths and POIs
2. **`KMZ_INTEGRATION_GUIDE.md`** - Comprehensive documentation
3. **`map_page_with_kmz_example.dart`** - Complete example implementation

## Installation (Run from `mobile/` directory)

### 1. Install Dependencies

```powershell
flutter pub get
```

### 2. Add Your KMZ File

Create the assets folder and add your KMZ file:

```powershell
mkdir assets\trails
# Copy your .kmz file to: mobile\assets\trails\your_trails.kmz
```

### 3. Update `pubspec.yaml`

Uncomment and add the assets section:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/trails/
```

## Quick Integration into `map_page.dart`

### Step 1: Add Import

```dart
import '../services/kmz_service.dart';
```

### Step 2: Add Fields to `_MapPageState`

```dart
class _MapPageState extends State<MapPage> {
  // ... existing fields ...
  
  // Add these:
  final KmzService _kmzService = KmzService();
  List<Trail> _kmzTrails = [];
  List<PointOfInterest> _kmzPois = [];
  bool _showTrailPaths = true;
```

### Step 3: Load KMZ Data in `initState()`

```dart
@override
void initState() {
  super.initState();
  _loadRoutes();
  _loadKmzData(); // Add this
}

Future<void> _loadKmzData() async {
  try {
    final data = await _kmzService.parseKmzFromAssets(
      'assets/trails/your_trails.kmz'  // Change to your file name
    );
    
    setState(() {
      _kmzTrails = data.trails;
      _kmzPois = data.pois;
    });
    
    debugPrint('Loaded ${_kmzTrails.length} trails and ${_kmzPois.length} POIs');
  } catch (e) {
    debugPrint('Error loading KMZ: $e');
  }
}
```

### Step 4: Add Polylines to Map

In your `FlutterMap` widget's `children` list, add the `PolylineLayer`:

```dart
FlutterMap(
  mapController: _mapController,
  options: MapOptions(/* ... */),
  children: [
    TileLayer(/* ... */),
    
    // Add this: Draw trail paths
    if (_kmzTrails.isNotEmpty)
      PolylineLayer(
        polylines: _kmzTrails.map((trail) => Polyline(
          points: trail.coordinates,
          strokeWidth: 4.0,
          color: Colors.blue,
          borderStrokeWidth: 1.0,
          borderColor: Colors.white,
        )).toList(),
      ),
    
    // Add this: Draw POI markers
    if (_kmzPois.isNotEmpty)
      MarkerLayer(
        markers: _kmzPois.map((poi) => Marker(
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
    
    // Your existing MarkerLayer for stores, alerts, etc.
    MarkerLayer(markers: [/* ... */]),
  ],
)
```

### Step 5: Add POI Info Method

```dart
void _showPoiInfo(PointOfInterest poi) {
  showModalBottomSheet(
    context: context,
    builder: (context) => Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            poi.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (poi.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(poi.description),
          ],
        ],
      ),
    ),
  );
}
```

## Testing

1. Run your app: `flutter run -d edge` (or your preferred device)
2. You should see trail paths drawn on the map
3. POI markers should be visible and tappable
4. Check console for any errors

## What Your KMZ File Should Contain

Your KMZ file should have:
- **LineString** elements for trail paths (with coordinates)
- **Point** elements for POIs (viewpoints, rest areas, etc.)
- **Names and descriptions** for each placemark

Example KML structure inside your KMZ:
```xml
<Placemark>
  <name>Mountain Trail</name>
  <description>Beautiful scenic trail</description>
  <LineString>
    <coordinates>
      -73.096216,6.732396,0
      -73.096300,6.732500,0
    </coordinates>
  </LineString>
</Placemark>
```

## Troubleshooting

### "No KML file found in KMZ archive"
- Your file might be a plain KML, not KMZ
- Try renaming it to `.zip` and extracting to verify it contains a `.kml` file

### "Target of URI doesn't exist"
- Run `flutter pub get` again
- Check that `archive` and `xml` packages are in `pubspec.yaml`

### Trail not displaying
- Check console for "Loaded X trails" message
- Verify coordinates are in the correct format (longitude, latitude)
- Make sure trail coordinates are within your map viewport

### Performance issues
- If you have large trails (>1000 points), consider simplifying them
- Load trails on-demand based on zoom level

## Advanced Features

See `docs/KMZ_INTEGRATION_GUIDE.md` for:
- Matching KMZ trails with backend routes
- Color-coding trails by difficulty
- Zooming to specific trails
- Filtering POIs by type
- Trail distance calculations

## Need Help?

- Check the full guide: `docs/KMZ_INTEGRATION_GUIDE.md`
- See example implementation: `lib/examples/map_page_with_kmz_example.dart`
- Review the service code: `lib/services/kmz_service.dart`
