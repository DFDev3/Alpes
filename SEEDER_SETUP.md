# 🌱 Routes Seeder Setup Guide

## Overview
I've created a Django management command to seed initial route data into your database. Two routes have been configured:
1. **Camino Zapatoca - La Fuente** (20 km, 6h 30m)
2. **Camino La Fuente - Guane** (13.8 km, 5 horas)

---

## 📁 Directory Structure Created

```
backend/
├── media/
│   └── rutas/
│       ├── 1/
│       │   ├── 1.jpg  (Placeholder)
│       │   └── 2.jpg  (Placeholder)
│       └── 2/
│           ├── 1.jpg  (Placeholder)
│           └── 2.jpg  (Placeholder)
├── apps/
│   └── routes/
│       └── management/
│           └── commands/
│               └── seed_routes.py  (NEW - Seeder command)
```

---

## 🚀 How to Use

### **Option 1: Running Locally (Terminal)**

1. **Activate your virtual environment:**
   ```bash
   # Windows
   venv\Scripts\activate
   
   # Mac/Linux
   source venv/bin/activate
   ```

2. **Install dependencies:**
   ```bash
   pip install -r requirements/development.txt
   ```

3. **Setup database (migrations + superuser):**
   ```bash
   python manage.py setup_db --create-superuser
   ```

4. **Seed the routes:**
   ```bash
   python manage.py seed_routes
   ```

5. **Start development server:**
   ```bash
   python manage.py runserver
   ```

### **Option 2: Running with Docker**

1. **Start services:**
   ```bash
   docker-compose -f docker-compose.dev.yml up --build
   ```

2. **In another terminal, seed the database:**
   ```bash
   docker-compose -f docker-compose.dev.yml exec backend python manage.py seed_routes
   ```

---

## 📸 Adding Actual Route Images

The seeder currently uses placeholder files. To replace them with actual images:

1. Replace files in `backend/media/rutas/`:
   - `1/1.jpg` - Main image for "Camino Zapatoca - La Fuente"
   - `1/2.jpg` - Secondary image for "Camino Zapatoca - La Fuente"
   - `2/1.jpg` - Main image for "Camino La Fuente - Guane"
   - `2/2.jpg` - Secondary image for "Camino La Fuente - Guane"

2. Images should be:
   - **Format:** JPEG or PNG
   - **Recommended size:** 1200x800px (landscape)
   - **Quality:** High resolution for mobile display

---

## 📊 Seeded Route Data

### Route 1: Camino Zapatoca - La Fuente

**Details:**
- Distance: 20 km
- Duration: 6.5 hours
- Difficulty: MODERADA (Moderate)
- Images: 2

**Description (Spanish):**
> Recorre los caminos ancestrales del territorio. Un viaje de 20 km a través de un hermoso bosque andino que conecta el casco urbano de Zapatoca con el corregimiento de La Fuente. Pavimentado en el siglo XIX por el ingeniero alemán Geo Von Lengerke, este camino de origen precolombino es muy utilizado por la comunidad y ofrece vistas espectaculares del Cañón del Suárez.

**Available in:** Spanish (es), English (en), French (fr)

---

### Route 2: Camino La Fuente - Guane

**Details:**
- Distance: 13.8 km
- Duration: 5 hours
- Difficulty: MODERADA (Moderate)
- Images: 2

**Description (Spanish):**
> Sigue los pasos de los antiguos comerciantes recorriendo el camino entre La Fuente y Guane. Este tramo une Barichara y Zapatoca a través del famoso puente Lengerke o puente Ruedas. Un viaje de 13.8 km por las entrañas del bosque seco tropical, con vistas impresionantes del Cañón del Suárez. Se recomienda comenzar con las primeras luces del día.

**Available in:** Spanish (es), English (en), French (fr)

---

## 🔍 Verify the Seeded Data

### Check via API
```bash
# Get all routes
curl http://localhost:8000/api/v1/routes/

# Get specific route (replace UUID)
curl http://localhost:8000/api/v1/routes/{route_id}/
```

### Check via Django Admin
1. Go to: `http://localhost:8000/admin/`
2. Login with superuser credentials
3. Navigate to "Rutas" section

### Check via Database
```bash
# Local MySQL
mysql -u root -p alpes_andes_dev
SELECT * FROM routes_ruta;
SELECT * FROM routes_imagenruta;
```

---

## 📝 File Locations

| File | Location |
|------|----------|
| **Seeder Command** | `backend/apps/routes/management/commands/seed_routes.py` |
| **Route Images** | `backend/media/rutas/{route_id}/{image_order}.jpg` |
| **Setup Script** | `backend/apps/users/management/commands/setup_db.py` |

---

## 🛠️ Command Options

### Seed Routes Command
```bash
# Seed all routes
python manage.py seed_routes

# The command will skip routes that already exist
```

### Setup DB Command (for reference)
```bash
# Complete setup with superuser
python manage.py setup_db --create-superuser

# Just run migrations
python manage.py setup_db

# Reset database (removes all data first)
python manage.py setup_db --reset
```

---

## ⚙️ Configuration Details

### Route Model Fields
- `nombre_i18n` - JSON field with multilingual names (es, en, fr)
- `descripcion_i18n` - JSON field with multilingual descriptions
- `distancia_km` - Distance in kilometers
- `duracion_horas` - Duration in hours
- `dificultad` - Difficulty level (FACIL, MODERADA, DIFICIL)
- `geofence_polygon` - GeoJSON polygon for route boundary (optional)

### ImagenRuta Model Fields
- `ruta` - Foreign key to Ruta
- `imagen_url` - URL path to image
- `orden` - Display order (1, 2, etc.)

---

## 📄 Notes

- Images are referenced by URL path, not stored as file fields
- The seeder uses `/media/rutas/` as the base URL path
- Routes are marked as `MODERADA` difficulty by default
- All content is multilingual (Spanish, English, French)
- Timestamps are automatically set on creation

---

## 🚨 Troubleshooting

### Django not found
```bash
# Activate virtual environment first
venv\Scripts\activate  # Windows
source venv/bin/activate  # Mac/Linux
```

### Database connection error
```bash
# Make sure MySQL is running
# For Docker: docker-compose -f docker-compose.dev.yml up mysql
# For local: Check your local MySQL service
```

### Images not loading
```bash
# Ensure images exist in the correct path
backend/media/rutas/{route_id}/{image_order}.jpg

# Make sure Django's static/media files are configured correctly
```

---

## 📞 Next Steps

1. ✅ Activate your environment
2. ✅ Run migrations: `python manage.py migrate`
3. ✅ Run seeder: `python manage.py seed_routes`
4. ✅ Add actual route images
5. ✅ Test via API or admin panel

Happy seeding! 🌱

