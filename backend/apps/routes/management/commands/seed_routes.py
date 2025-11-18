"""
Django management command to seed initial routes data.
Usage: python manage.py seed_routes
"""

import os
from django.core.management.base import BaseCommand # type: ignore
from apps.routes.models import Ruta, ImagenRuta


class Command(BaseCommand):
    help = "Seed initial hiking routes data into the database"

    def handle(self, *args, **options):
        base_url = os.getenv("SEED_MEDIA_BASE_URL", "http://127.0.0.1:8000")

        def normalize_url(url: str) -> str:
            if not url:
                return url
            # If already absolute, return as is
            if url.startswith("http://") or url.startswith("https://"):
                return url
            # Ensure leading slash and join with base_url
            if not url.startswith("/"):
                url = f"/{url}"
            return f"{base_url}{url}"

        self.stdout.write(self.style.SUCCESS("\n" + "=" * 50))
        self.stdout.write(self.style.SUCCESS("   SEEDING ROUTES DATA"))
        self.stdout.write(self.style.SUCCESS("=" * 50 + "\n"))

        routes_data = [
            {
                "nombre_i18n": {
                    "es": "Camino Zapatoca - La Fuente",
                    "en": "Zapatoca - La Fuente Trail",
                    "fr": "Sentier Zapatoca - La Fuente",
                },
                "descripcion_i18n": {
                    "es": "Recorre los caminos ancestrales del territorio. Un viaje de 20 km a través de un hermoso bosque andino que conecta el casco urbano de Zapatoca con el corregimiento de La Fuente. Pavimentado en el siglo XIX por el ingeniero alemán Geo Von Lengerke, este camino de origen precolombino es muy utilizado por la comunidad y ofrece vistas espectaculares del Cañón del Suárez.",
                    "en": "Follow the ancestral paths of the territory. A 20 km journey through a beautiful Andean forest connecting Zapatoca's town center with the La Fuente district. Paved in the 19th century by German engineer Geo Von Lengerke, this pre-Columbian trail offers spectacular views of the Suárez Canyon.",
                    "fr": "Suivez les chemins ancestraux du territoire. Un voyage de 20 km à travers une belle forêt andine reliant le centre-ville de Zapatoca au district de La Fuente. Pavée au XIXe siècle par l'ingénieur allemand Geo Von Lengerke, cette piste précolombienne offre des vues spectaculaires du Canyon du Suárez.",
                },
                "distancia_km": 20.0,
                "duracion_horas": 6.5,
                "dificultad_i18n": {
                    "es": "Dificil",
                    "en": "Hard",
                    "fr": "Difficile",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/zapatoca_fuente/banner.jpg",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/zapatoca_fuente/mapa.jpg",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/zapatoca_fuente/elevacion.jpg",
                        "orden": 2,
                    },
                ],
            },
            {
                "nombre_i18n": {
                    "es": "Camino La Fuente - Guane",
                    "en": "La Fuente - Guane Trail",
                    "fr": "Sentier La Fuente - Guane",
                },
                "descripcion_i18n": {
                    "es": "Sigue los pasos de los antiguos comerciantes recorriendo el camino entre La Fuente y Guane. Este tramo une Barichara y Zapatoca a través del famoso puente Lengerke o puente Ruedas. Un viaje de 13.8 km por las entrañas del bosque seco tropical, con vistas impresionantes del Cañón del Suárez. Se recomienda comenzar con las primeras luces del día.",
                    "en": "Follow the footsteps of ancient traders along the path between La Fuente and Guane. This section connects Barichara and Zapatoca through the famous Lengerke Bridge. A 13.8 km journey through the tropical dry forest with impressive views of the Suárez Canyon. Recommended to start at dawn.",
                    "fr": "Suivez les traces des anciens marchands entre La Fuente et Guane. Cette section relie Barichara et Zapatoca via le célèbre pont de Lengerke. Un voyage de 13,8 km à travers la forêt tropicale sèche avec des vues impressionnantes du Canyon du Suárez. Recommandé de commencer à l'aube.",
                },
                "distancia_km": 13.8,
                "duracion_horas": 5.0,
                "dificultad_i18n": {
                    "es": "Facil",
                    "en": "Easy",
                    "fr": "Facile",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/fuente_guane/banner.jpg",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/fuente_guane/mapa.jpg",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/fuente_guane/elevacion.jpg",
                        "orden": 2,
                    },
                ],
            },
        ]

        created_count = 0
        skipped_count = 0

        for route_data in routes_data:
            nombre_es = route_data["nombre_i18n"]["es"]
            
            # Check if route already exists
            if Ruta.objects.filter(nombre_i18n__es=nombre_es).exists():
                self.stdout.write(
                    self.style.WARNING(f"⚠️  Route '{nombre_es}' already exists, skipping...")
                )
                skipped_count += 1
                continue

            try:
                # Extract image data
                imagenes_data = route_data.pop("imagenes", [])

                # Create route
                ruta = Ruta.objects.create(**route_data)

                # Create route images (normalize URL to absolute)
                for imagen_data in imagenes_data:
                    imagen_data = imagen_data.copy()
                    imagen_data["imagen_url"] = normalize_url(imagen_data.get("imagen_url", ""))
                    ImagenRuta.objects.create(ruta=ruta, **imagen_data)

                self.stdout.write(
                    self.style.SUCCESS(f"✓ Created route: {nombre_es}")
                )
                for img in imagenes_data:
                    self.stdout.write(
                        self.style.SUCCESS(f"  └─ Image {img['orden']}: {img['imagen_url']}")
                    )
                created_count += 1

            except Exception as e:
                self.stdout.write(
                    self.style.ERROR(f"✗ Error creating route '{nombre_es}': {str(e)}")
                )

        # Normalize any existing relative image URLs to absolute
        updated_images = 0
        for img in ImagenRuta.objects.all():
            url = img.imagen_url or ""
            if not url.startswith("http://") and not url.startswith("https://"):
                img.imagen_url = normalize_url(url)
                img.save(update_fields=["imagen_url"])
                updated_images += 1

        # Optional cleanup: remove legacy numeric-folder images like /media/rutas/1/1.jpg
        removed_legacy = 0
        from urllib.parse import urlparse
        import re
        numeric_segment = re.compile(r"^\d+$")
        for img in ImagenRuta.objects.all():
            try:
                parsed = urlparse(img.imagen_url)
                parts = parsed.path.split('/')
                # expect ['', 'media', 'rutas', '<segment>', '<file>']
                if len(parts) >= 5 and parts[2] == 'rutas' and numeric_segment.match(parts[3] or ''):
                    img.delete()
                    removed_legacy += 1
            except Exception:
                continue

        self.stdout.write(self.style.SUCCESS("\n" + "=" * 50))
        self.stdout.write(
            self.style.SUCCESS(f"✓ Created: {created_count} | ⚠️  Skipped: {skipped_count}")
        )
        self.stdout.write(self.style.SUCCESS(f"✓ Updated images to absolute URLs: {updated_images}"))
        if removed_legacy:
            self.stdout.write(self.style.SUCCESS(f"✓ Removed legacy numeric images: {removed_legacy}"))
        self.stdout.write(self.style.SUCCESS("=" * 50 + "\n"))

        self.stdout.write(
            self.style.WARNING(
                "📸 Important: Place per-route images using slugs, not numbers:\n"
                "   - backend/media/rutas/zapatoca_fuente/banner.jpg (cover)\n"
                "   - backend/media/rutas/zapatoca_fuente/mapa.jpg\n"
                "   - backend/media/rutas/zapatoca_fuente/elevacion.jpg\n"
                "   - backend/media/rutas/fuente_guane/banner.jpg (cover)\n"
                "   - backend/media/rutas/fuente_guane/mapa.jpg\n"
                "   - backend/media/rutas/fuente_guane/elevacion.jpg\n"
                "   These will be served at http://127.0.0.1:8000/media/... by Django dev server.\n"
            )
        )

