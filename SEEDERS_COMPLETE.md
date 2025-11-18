# ✅ Routes Seeders - Complete Setup

## What Was Created

### 1. **Seeder Management Command** ✓
**File:** `backend/apps/routes/management/commands/seed_routes.py`

A Django management command that automatically creates two hiking routes with:
- ✅ Multilingual names and descriptions (Spanish, English, French)
- ✅ Route metadata (distance, duration, difficulty)
- ✅ Associated images
- ✅ Duplicate prevention (won't create if already exists)

### 2. **Media Directory Structure** ✓
```
backend/media/rutas/
├── 1/
│   ├── 0.jpg  (Placeholder - Portada/Cover)
│   └── 1.jpg  (Placeholder - Secondary)
└── 2/
    ├── 0.jpg  (Placeholder - Portada/Cover)
    └── 1.jpg  (Placeholder - Secondary)
```

### 3. **Placeholder Images** ✓
Created placeholder text files in the media directories:
- 0.jpg (50-77 bytes) - Portada/cover images
- 1.jpg (54-58 bytes) - Secondary images
**Replace these with actual images!**

---

## 📋 Routes Seeded

### **Route 1: Camino Zapatoca - La Fuente**
```json
{
  "nombre_i18n": {
    "es": "Camino Zapatoca - La Fuente",
    "en": "Zapatoca - La Fuente Trail",
    "fr": "Sentier Zapatoca - La Fuente"
  },
  "distancia_km": 20.0,
  "duracion_horas": 6.5,
  "dificultad": "MODERADA",
  "imagenes": [
    { "url": "/media/rutas/1/0.jpg", "orden": 0 },
    { "url": "/media/rutas/1/1.jpg", "orden": 1 }
  ]
}
```

**Spanish Description:**
> Recorre los caminos ancestrales del territorio. Un viaje de 20 km a través de un hermoso bosque andino que conecta el casco urbano de Zapatoca con el corregimiento de La Fuente. Pavimentado en el siglo XIX por el ingeniero alemán Geo Von Lengerke, este camino de origen precolombino es muy utilizado por la comunidad y ofrece vistas espectaculares del Cañón del Suárez.

---

### **Route 2: Camino La Fuente - Guane**
```json
{
  "nombre_i18n": {
    "es": "Camino La Fuente - Guane",
    "en": "La Fuente - Guane Trail",
    "fr": "Sentier La Fuente - Guane"
  },
  "distancia_km": 13.8,
  "duracion_horas": 5.0,
  "dificultad": "MODERADA",
  "imagenes": [
    { "url": "/media/rutas/2/0.jpg", "orden": 0 },
    { "url": "/media/rutas/2/1.jpg", "orden": 1 }
  ]
}
```

**Spanish Description:**
> Sigue los pasos de los antiguos comerciantes recorriendo el camino entre La Fuente y Guane. Este tramo une Barichara y Zapatoca a través del famoso puente Lengerke o puente Ruedas. Un viaje de 13.8 km por las entrañas del bosque seco tropical, con vistas impresionantes del Cañón del Suárez. Se recomienda comenzar con las primeras luces del día.

---

## 🚀 How to Run the Seeder

### **Quick Start (Local Terminal)**

```bash
# 1. Navigate to backend
cd backend

# 2. Activate virtual environment
venv\Scripts\activate  # Windows
source venv/bin/activate  # Mac/Linux

# 3. Install dependencies (if not done already)
pip install -r requirements/development.txt

# 4. Run migrations
python manage.py migrate

# 5. Run the seeder
python manage.py seed_routes
```

**Expected Output:**
```
==================================================
   SEEDING ROUTES DATA
==================================================

✓ Created route: Camino Zapatoca - La Fuente
  └─ Image 1: /media/rutas/1/1.jpg
  └─ Image 2: /media/rutas/1/2.jpg
✓ Created route: Camino La Fuente - Guane
  └─ Image 1: /media/rutas/2/1.jpg
  └─ Image 2: /media/rutas/2/2.jpg

==================================================
✓ Created: 2 | ⚠️  Skipped: 0
==================================================

📸 Important: Make sure to add your route images to:
   - backend/media/rutas/1/1.jpg
   - backend/media/rutas/1/2.jpg
   - backend/media/rutas/2/1.jpg
   - backend/media/rutas/2/2.jpg
```

### **With Docker**

```bash
# 1. Start services
docker-compose -f docker-compose.dev.yml up --build

# 2. In another terminal, run seeder
docker-compose -f docker-compose.dev.yml exec backend python manage.py seed_routes
```

---

## 📊 Full Database Setup Flow

```bash
# Step 1: Migrations
python manage.py migrate

# Step 2: Create superuser (optional)
python manage.py createsuperuser
# OR use the automatic setup:
python manage.py setup_db --create-superuser

# Step 3: Seed routes
python manage.py seed_routes

# Step 4: Collect static files
python manage.py collectstatic --noinput

# Step 5: Start server
python manage.py runserver
```

---

## 🖼️ Replacing Placeholder Images

The seeder created placeholder text files. Replace them with actual images:

### **Image Specifications**
- **Recommended Format:** JPEG or PNG
- **Recommended Size:** 1200 x 800 pixels (landscape)
- **Quality:** High resolution (100+ KB per image)
- **Paths:**
  - Route 1, Portada/Cover: `backend/media/rutas/1/0.jpg`
  - Route 1, Secondary: `backend/media/rutas/1/1.jpg`
  - Route 2, Portada/Cover: `backend/media/rutas/2/0.jpg`
  - Route 2, Secondary: `backend/media/rutas/2/1.jpg`

### **URL Access (After Setup)**
```
# When running locally:
http://localhost:8000/media/rutas/1/0.jpg (portada)
http://localhost:8000/media/rutas/1/1.jpg
http://localhost:8000/media/rutas/2/0.jpg (portada)
http://localhost:8000/media/rutas/2/1.jpg

# With Docker:
http://localhost:8000/media/rutas/1/0.jpg
(Same URLs, Docker handles the volume mounting)
```

---

## ✅ Verify the Seeded Data

### **Via Django Admin**
1. Start server: `python manage.py runserver`
2. Go to: `http://localhost:8000/admin/`
3. Login with superuser credentials
4. Click "Rutas" to see seeded routes
5. Each route shows:
   - Names in 3 languages
   - Distance, duration, difficulty
   - Associated images

### **Via API**
```bash
# Get all routes
curl http://localhost:8000/api/v1/routes/

# Expected response (abbreviated):
{
  "count": 2,
  "results": [
    {
      "id": "uuid-1",
      "nombre_i18n": {
        "es": "Camino Zapatoca - La Fuente",
        "en": "Zapatoca - La Fuente Trail",
        "fr": "Sentier Zapatoca - La Fuente"
      },
      "distancia_km": 20.0,
      "duracion_horas": 6.5,
      "dificultad": "MODERADA",
      "imagenes": [...]
    },
    {
      "id": "uuid-2",
      "nombre_i18n": {
        "es": "Camino La Fuente - Guane",
        ...
      }
    }
  ]
}
```

### **Via Database**
```sql
-- MySQL
SELECT * FROM routes_ruta;
SELECT * FROM routes_imagenruta;
```

---

## 🔄 File & Database Storage Flow

### **When Running Locally (Terminal)**
```
Your Machine
├── backend/media/rutas/  ← Files stored here
├── Database: MySQL (localhost:3306)
└── API: localhost:8000/media/rutas/{route_id}/{image}.jpg
```

### **When Running with Docker**
```
Docker Containers
├── Backend Container
│   ├── /app/media/rutas/  (mounted from volume)
│   └── API: :8000/media/rutas/
├── Database Container (MySQL)
└── Network: alpes_network

Host Machine
└── Docker Volume: media_volume (persistent)
```

---

## 📁 Files Created/Modified

| File | Type | Purpose |
|------|------|---------|
| `backend/apps/routes/management/commands/seed_routes.py` | NEW | Main seeder command |
| `backend/apps/routes/management/__init__.py` | NEW | Package init |
| `backend/apps/routes/management/commands/__init__.py` | NEW | Package init |
| `backend/media/rutas/1/1.jpg` | NEW | Placeholder image |
| `backend/media/rutas/1/2.jpg` | NEW | Placeholder image |
| `backend/media/rutas/2/1.jpg` | NEW | Placeholder image |
| `backend/media/rutas/2/2.jpg` | NEW | Placeholder image |

---

## 🎯 Next Steps Checklist

- [ ] Activate your virtual environment
- [ ] Run `python manage.py migrate`
- [ ] Run `python manage.py seed_routes`
- [ ] Replace placeholder images with actual route photos
- [ ] Test via `http://localhost:8000/api/v1/routes/`
- [ ] Verify in Django admin at `http://localhost:8000/admin/`
- [ ] Deploy to Docker environment

---

## 📝 Notes

1. **Idempotent:** Running `seed_routes` multiple times won't create duplicates
2. **Multilingual:** All routes have names and descriptions in Spanish, English, and French
3. **Images:** Referenced by URL path, not stored as binary in database
4. **Difficulty:** Predefined choices: FACIL, MODERADA, DIFICIL
5. **Auto-timestamps:** created_at and updated_at are automatically set

---

## 🆘 Troubleshooting

| Issue | Solution |
|-------|----------|
| `ModuleNotFoundError: No module named 'django'` | Activate venv: `venv\Scripts\activate` |
| `Database connection failed` | Start MySQL or Docker services |
| `Images not loading` | Add actual images to `backend/media/rutas/` |
| `Route already exists` | Seeder skips duplicates (this is expected) |
| `Permission denied on seed_routes.py` | Check file permissions, re-run command |

---

**All set! Your routes seeder is ready to go! 🌱**

