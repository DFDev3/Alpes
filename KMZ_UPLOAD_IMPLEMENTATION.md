# KMZ Upload Implementation Guide

## Overview

The system has been refactored to centralize KMZ file handling:
- **Web Admin Panel**: Upload KMZ files when creating/editing routes
- **Backend**: Parse KMZ files and extract trail coordinates automatically
- **Mobile App**: Fetch routes with trail coordinates from the API (no local parsing)

---

## Architecture Changes

### Before
```
Mobile App → Parse local KMZ files → Display trails
```

### After
```
Web Admin → Upload KMZ → Backend parses → Stores coordinates → Mobile fetches coordinates
```

---

## Backend Changes

### 1. Model Updates (`apps/routes/models.py`)

Added `kmz_file` field to `Ruta` model:

```python
class Ruta(UUIDModelMixin, TimeStampedModelMixin):
    # ... existing fields ...
    
    trail_coordinates = models.JSONField(
        _("trail coordinates"),
        null=True,
        blank=True,
        help_text="Array of [lat, lng] coordinates for the trail path",
    )
    
    kmz_file = models.FileField(  # NEW
        _("KMZ file"),
        upload_to="rutas/kmz/",
        null=True,
        blank=True,
        help_text="KMZ file containing trail coordinates",
    )
```

### 2. KMZ Parser (`apps/routes/kmz_parser.py`)

New utility to extract coordinates from KMZ files:

```python
from apps.routes.kmz_parser import parse_kmz_file

# Parse KMZ and get [[lat, lng], ...] coordinates
coordinates = parse_kmz_file(uploaded_file)
```

**Features:**
- Extracts KML from KMZ archive
- Parses LineString and Polygon coordinates
- Converts KML format (lng,lat,alt) to app format ([lat,lng])
- Handles namespaced and non-namespaced KML

### 3. Admin Serializer (`apps/routes/serializers.py`)

New `RutaAdminCreateSerializer` with KMZ support:

```python
class RutaAdminCreateSerializer(serializers.ModelSerializer):
    kmz_file = serializers.FileField(write_only=True, required=False)
    
    def create(self, validated_data):
        kmz_file = validated_data.pop("kmz_file", None)
        ruta = Ruta.objects.create(**validated_data)
        
        if kmz_file:
            coordinates = parse_kmz_file(kmz_file)
            ruta.trail_coordinates = coordinates
            ruta.kmz_file = kmz_file
            ruta.save()
        
        return ruta
```

**Validation:**
- File must be `.kmz` extension
- Max size: 10MB
- Automatically extracts coordinates on upload

### 4. Admin Views (`apps/routes/admin_views.py`)

Updated to support multipart/form-data:

```python
class AdminRutaViewSet(viewsets.ModelViewSet):
    parser_classes = [MultiPartParser, FormParser, JSONParser]
    
    def get_serializer_class(self):
        if self.action in ["create", "update", "partial_update"]:
            return RutaAdminCreateSerializer
        return RutaDetailSerializer
```

---

## Web Admin Panel Changes

### 1. API Service (`web/src/services/rutaService.ts`)

New TypeScript service for route management:

```typescript
import { createRuta, updateRuta, getRutas } from './services/rutaService';

// Create route with KMZ
const formData = {
  nombre_i18n: { es: "Ruta de los Santos", en: "Saints Route", fr: "Route des Saints" },
  descripcion_i18n: { ... },
  distancia_km: 12.5,
  duracion_horas: 4.5,
  dificultad_i18n: { es: "Moderada", en: "Moderate", fr: "Modéré" },
  kmz_file: selectedFile  // File object from input
};

const newRuta = await createRuta(formData);
```

### 2. Rutas Page (`web/src/pages/Rutas.tsx`)

Added KMZ upload section in "Mapa y Servicios" tab:

```tsx
<div className="space-y-2">
  <label>Archivo KMZ de la Ruta</label>
  <input
    type="file"
    accept=".kmz"
    onChange={(e) => {
      const file = e.target.files?.[0];
      // Handle KMZ file upload
    }}
  />
</div>
```

---

## Mobile App Changes

### No Changes Required! ✅

The mobile app (`lib/models/ruta.dart`) already supports `trail_coordinates` from the API:

```dart
class Ruta {
  final List<List<double>>? trailCoordinates;
  
  factory Ruta.fromJson(Map<String, dynamic> json) {
    return Ruta(
      // ... other fields ...
      trailCoordinates: json['trail_coordinates'] != null
          ? (json['trail_coordinates'] as List)
              .map((coord) => (coord as List)
                  .map((c) => (c as num).toDouble())
                  .toList())
              .toList()
          : null,
    );
  }
}
```

The map page (`lib/pages/map_page.dart`) uses `ruta.trailCoordinates` to render trails.

---

## Migration

Run the migration to add the `kmz_file` field:

```bash
cd backend
python manage.py migrate
```

Migration file: `apps/routes/migrations/0005_add_kmz_file.py`

---

## API Endpoints

### Public Endpoints (Mobile App)

**GET /api/v1/rutas/**
- Returns all routes with `trail_coordinates`
- No authentication required

**GET /api/v1/rutas/{id}/**
- Returns route details with `trail_coordinates`
- No authentication required

### Admin Endpoints (Web Panel)

**POST /api/v1/admin/rutas/**
- Create new route with KMZ upload
- Requires: `SUPER_ADMIN` authentication
- Content-Type: `multipart/form-data`

**PUT /api/v1/admin/rutas/{id}/**
- Update route with optional new KMZ file
- Requires: `SUPER_ADMIN` or `ADMIN_LOCAL` (with permission)
- Content-Type: `multipart/form-data`

**DELETE /api/v1/admin/rutas/{id}/**
- Delete route
- Requires: `SUPER_ADMIN` authentication

---

## Usage Workflow

### 1. Admin Creates Route (Web Panel)

1. Navigate to **Rutas** page
2. Click **"Agregar Ruta"**
3. Fill in route information:
   - Name (ES/EN/FR)
   - Description (ES/EN/FR)
   - Difficulty, Distance, Duration
4. Go to **"Mapa y Servicios"** tab
5. Upload KMZ file
6. Click **"Guardar Ruta"**

**Backend Process:**
- Receives multipart/form-data POST request
- Saves KMZ file to `media/rutas/kmz/`
- Parses KMZ and extracts coordinates
- Stores coordinates in `trail_coordinates` JSON field
- Returns created route with coordinates

### 2. Mobile App Fetches Routes

```dart
// App loads routes on startup
final routes = await RutaService().fetchRutas();

// Routes include trail_coordinates
for (var ruta in routes) {
  if (ruta.trailCoordinates != null) {
    // Draw trail on map using coordinates
    Polyline(
      points: ruta.trailCoordinates!
          .map((coord) => LatLng(coord[0], coord[1]))
          .toList(),
      color: _getTrailColorForRoute(ruta),
      strokeWidth: 4.0,
    );
  }
}
```

---

## File Structure

```
backend/
├── apps/routes/
│   ├── models.py              # Added kmz_file field
│   ├── serializers.py         # Added RutaAdminCreateSerializer
│   ├── admin_views.py         # Added MultiPartParser support
│   ├── kmz_parser.py          # NEW - KMZ parsing utility
│   └── migrations/
│       └── 0005_add_kmz_file.py
├── media/rutas/kmz/           # KMZ files stored here

web/
├── src/
│   ├── services/
│   │   └── rutaService.ts     # NEW - API service for routes
│   └── pages/
│       └── Rutas.tsx          # Updated with KMZ upload UI

mobile/
├── lib/
│   ├── models/ruta.dart       # Already supports trail_coordinates
│   ├── services/ruta_service.dart  # Fetches from API
│   └── pages/map_page.dart    # Renders trails from API data
```

---

## Benefits

✅ **Centralized Management**: Upload KMZ once in admin panel  
✅ **No Mobile Parsing**: Mobile app just fetches coordinates  
✅ **Smaller App Size**: No KMZ parsing libraries needed in Flutter  
✅ **Version Control**: Backend stores both KMZ file and extracted coordinates  
✅ **Validation**: Backend validates KMZ format on upload  
✅ **Performance**: Mobile app gets pre-processed coordinates  

---

## Testing

### Test KMZ Upload (Backend)

```bash
curl -X POST http://localhost:8000/api/v1/admin/rutas/ \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -F "nombre_i18n={\"es\":\"Test Route\",\"en\":\"Test Route\",\"fr\":\"Route Test\"}" \
  -F "descripcion_i18n={\"es\":\"Test\",\"en\":\"Test\",\"fr\":\"Test\"}" \
  -F "dificultad_i18n={\"es\":\"Moderada\",\"en\":\"Moderate\",\"fr\":\"Modéré\"}" \
  -F "distancia_km=10.5" \
  -F "duracion_horas=3.0" \
  -F "kmz_file=@path/to/your/trail.kmz"
```

### Test Mobile App Fetch

```dart
// In your Flutter test or app
final service = RutaService();
final rutas = await service.fetchRutas();

print('Loaded ${rutas.length} routes');
for (var ruta in rutas) {
  if (ruta.trailCoordinates != null) {
    print('${ruta.nombre}: ${ruta.trailCoordinates!.length} coordinates');
  }
}
```

---

## Troubleshooting

### Issue: "No KML file found in KMZ archive"
- **Cause**: Invalid KMZ file format
- **Solution**: Ensure KMZ contains a `.kml` file inside

### Issue: "File size must be less than 10MB"
- **Cause**: KMZ file too large
- **Solution**: Compress or reduce trail resolution

### Issue: Mobile app shows no trail
- **Cause**: `trail_coordinates` is null or empty
- **Solution**: Check backend route has valid KMZ uploaded

### Issue: Coordinates in wrong format
- **Cause**: KML uses lng,lat but app expects lat,lng
- **Solution**: Parser already handles this conversion automatically

---

## Next Steps

1. ✅ Run migration: `python manage.py migrate`
2. ✅ Test KMZ upload via web admin
3. ✅ Verify mobile app fetches and displays trails
4. 🔄 Add authentication to web admin API calls
5. 🔄 Add progress indicator for KMZ upload
6. 🔄 Add trail preview after KMZ upload (optional)

---

## References

- KML/KMZ Specification: https://developers.google.com/kml/documentation/kmlreference
- Django FileField: https://docs.djangoproject.com/en/4.2/ref/models/fields/#filefield
- Multipart Form Data: https://www.django-rest-framework.org/api-guide/parsers/#multipartparser
