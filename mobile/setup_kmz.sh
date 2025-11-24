#!/bin/bash

# KMZ Trail Integration Quick Start Script
# Run this from the mobile directory

echo "=========================================="
echo "KMZ Trail Integration Setup"
echo "=========================================="
echo ""

# Step 1: Install dependencies
echo "📦 Installing required packages..."
flutter pub get

if [ $? -ne 0 ]; then
    echo "❌ Failed to install packages"
    exit 1
fi

echo "✅ Packages installed successfully"
echo ""

# Step 2: Create assets directory
echo "📁 Creating assets directory structure..."
mkdir -p assets/trails

if [ $? -eq 0 ]; then
    echo "✅ Assets directory created: assets/trails/"
    echo ""
    echo "📍 Next steps:"
    echo "   1. Place your .kmz file in: mobile/assets/trails/"
    echo "   2. Update pubspec.yaml to include assets (see below)"
    echo ""
    echo "Add this to your pubspec.yaml under 'flutter:':"
    echo ""
    echo "flutter:"
    echo "  uses-material-design: true"
    echo "  assets:"
    echo "    - assets/trails/"
    echo ""
else
    echo "⚠️  Could not create assets directory (may already exist)"
fi

# Step 3: Display integration instructions
echo "=========================================="
echo "Integration Steps"
echo "=========================================="
echo ""
echo "1️⃣  Add your KMZ file:"
echo "   - Copy your .kmz file to: mobile/assets/trails/your_file.kmz"
echo ""
echo "2️⃣  Update pubspec.yaml:"
echo "   - Uncomment the assets section"
echo "   - Add: assets: [assets/trails/]"
echo ""
echo "3️⃣  In map_page.dart, add at the top:"
echo "   import '../services/kmz_service.dart';"
echo ""
echo "4️⃣  In _MapPageState class, add:"
echo "   final KmzService _kmzService = KmzService();"
echo "   List<Trail> _kmzTrails = [];"
echo "   List<PointOfInterest> _kmzPois = [];"
echo ""
echo "5️⃣  In initState(), add:"
echo "   _loadKmzData();"
echo ""
echo "6️⃣  Add the load method:"
echo "   Future<void> _loadKmzData() async {"
echo "     try {"
echo "       final data = await _kmzService.parseKmzFromAssets("
echo "         'assets/trails/your_file.kmz'"
echo "       );"
echo "       setState(() {"
echo "         _kmzTrails = data.trails;"
echo "         _kmzPois = data.pois;"
echo "       });"
echo "     } catch (e) {"
echo "       debugPrint('KMZ load error: \$e');"
echo "     }"
echo "   }"
echo ""
echo "7️⃣  Add PolylineLayer to your FlutterMap children:"
echo "   PolylineLayer("
echo "     polylines: _kmzTrails.map((trail) => Polyline("
echo "       points: trail.coordinates,"
echo "       strokeWidth: 4.0,"
echo "       color: Colors.blue,"
echo "     )).toList(),"
echo "   ),"
echo ""
echo "=========================================="
echo "📚 Documentation"
echo "=========================================="
echo ""
echo "Full guide: docs/KMZ_INTEGRATION_GUIDE.md"
echo "Example code: lib/examples/map_page_with_kmz_example.dart"
echo "Service: lib/services/kmz_service.dart"
echo ""
echo "✅ Setup complete! Run 'flutter run' to test."
echo ""
