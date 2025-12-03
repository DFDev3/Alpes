"""
Django management command to seed initial routes data.
Usage: python manage.py seed_routes
"""

import os
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path
from django.core.management.base import BaseCommand # type: ignore
from apps.routes.models import Ruta, ImagenRuta


class Command(BaseCommand):
    help = "Seed initial hiking routes data into the database"

    def add_arguments(self, parser):
        parser.add_argument(
            '--skip-trails',
            action='store_true',
            help='Skip automatic trail import from KMZ file'
        )
        parser.add_argument(
            '--kmz-path',
            type=str,
            default='../mobile/assets/trails/Track_Senderos.kmz',
            help='Path to KMZ file for trail import (default: ../mobile/assets/trails/Track_Senderos.kmz)'
        )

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

        # Delete all existing routes and their images
        deleted_images = ImagenRuta.objects.count()
        deleted_routes = Ruta.objects.count()
        ImagenRuta.objects.all().delete()
        Ruta.objects.all().delete()
        
        if deleted_routes > 0 or deleted_images > 0:
            self.stdout.write(
                self.style.WARNING(f"🗑️  Deleted {deleted_routes} existing routes and {deleted_images} images")
            )

        routes_data = [
            {
                "orden": 1,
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
                        "imagen_url": "/media/rutas/01_zapatoca-fuente/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/01_zapatoca-fuente/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/01_zapatoca-fuente/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
            {
                "orden": 2,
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
                        "imagen_url": "/media/rutas/02_fuente-guane/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/02_fuente-guane/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/02_fuente-guane/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
            {
                "orden": 3,
                "nombre_i18n": {
                    "es": "Camino Guane - Barichara",
                    "en": "Guane - Barichara Trail",
                    "fr": "Sentier Guane - Barichara",
                },
                "descripcion_i18n": {
                    "es": "El camino más icónico de la región, empedrado por los indígenas Guanes. Un recorrido de 9 km que conecta el pueblo colonial de Guane con Barichara, conocido como 'el pueblo más bonito de Colombia'. El camino atraviesa paisajes de bosque seco tropical con vistas panorámicas impresionantes.",
                    "en": "The most iconic trail in the region, stone-paved by the indigenous Guane people. A 9 km route connecting the colonial village of Guane with Barichara, known as 'Colombia's most beautiful town'. The trail crosses dry tropical forest landscapes with stunning panoramic views.",
                    "fr": "Le sentier le plus emblématique de la région, pavé de pierres par les indigènes Guanes. Un parcours de 9 km reliant le village colonial de Guane à Barichara, connu comme 'le plus beau village de Colombie'. Le sentier traverse des paysages de forêt tropicale sèche avec des vues panoramiques époustouflantes.",
                },
                "distancia_km": 9.0,
                "duracion_horas": 2.5,
                "dificultad_i18n": {
                    "es": "Facil",
                    "en": "Easy",
                    "fr": "Facile",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/03_guane-barichara/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/03_guane-barichara/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/03_guane-barichara/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
            {
                "orden": 4,
                "nombre_i18n": {
                    "es": "Camino Barichara - Villanueva",
                    "en": "Barichara - Villanueva Trail",
                    "fr": "Sentier Barichara - Villanueva",
                },
                "descripcion_i18n": {
                    "es": "Una ruta desafiante de 15.5 km que conecta Barichara con el municipio de Villanueva. El camino ofrece vistas espectaculares del río Suárez y atraviesa bosques andinos con rica biodiversidad. Recomendado para excursionistas experimentados.",
                    "en": "A challenging 15.5 km route connecting Barichara with the municipality of Villanueva. The trail offers spectacular views of the Suárez River and crosses Andean forests with rich biodiversity. Recommended for experienced hikers.",
                    "fr": "Un parcours difficile de 15,5 km reliant Barichara à la municipalité de Villanueva. Le sentier offre des vues spectaculaires sur la rivière Suárez et traverse des forêts andines à la biodiversité riche. Recommandé pour les randonneurs expérimentés.",
                },
                "distancia_km": 15.5,
                "duracion_horas": 5.5,
                "dificultad_i18n": {
                    "es": "Dificil",
                    "en": "Hard",
                    "fr": "Difficile",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/04_barichara-villanueva/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/04_barichara-villanueva/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/04_barichara-villanueva/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
            {
                "orden": 5,
                "nombre_i18n": {
                    "es": "Camino Villanueva - Jordán",
                    "en": "Villanueva - Jordán Trail",
                    "fr": "Sentier Villanueva - Jordán",
                },
                "descripcion_i18n": {
                    "es": "Un recorrido moderado de 12.3 km entre Villanueva y el corregimiento de Jordán. El sendero serpentea por valles y colinas con vegetación exuberante, ofreciendo un ambiente tranquilo y paisajes pintorescos del campo santandereano.",
                    "en": "A moderate 12.3 km journey between Villanueva and the Jordán district. The trail winds through valleys and hills with lush vegetation, offering a peaceful atmosphere and picturesque landscapes of the Santander countryside.",
                    "fr": "Un parcours modéré de 12,3 km entre Villanueva et le district de Jordán. Le sentier serpente à travers vallées et collines avec une végétation luxuriante, offrant une atmosphère paisible et des paysages pittoresques de la campagne de Santander.",
                },
                "distancia_km": 12.3,
                "duracion_horas": 4.0,
                "dificultad_i18n": {
                    "es": "Moderado",
                    "en": "Moderate",
                    "fr": "Modéré",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/05_villanueva-jordan/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/05_villanueva-jordan/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/05_villanueva-jordan/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
            {
                "orden": 6,
                "nombre_i18n": {
                    "es": "Camino Jordán - Aratoca",
                    "en": "Jordán - Aratoca Trail",
                    "fr": "Sentier Jordán - Aratoca",
                },
                "descripcion_i18n": {
                    "es": "Un sendero de 10.2 km que conecta Jordán con el pintoresco municipio de Aratoca. El camino atraviesa bosques de niebla y ofrece vistas espectaculares de las montañas santandereanas. Ideal para observación de aves y disfrutar de la naturaleza en su estado más puro.",
                    "en": "A 10.2 km trail connecting Jordán with the picturesque municipality of Aratoca. The trail crosses cloud forests and offers spectacular views of the Santander mountains. Ideal for birdwatching and enjoying nature in its purest state.",
                    "fr": "Un sentier de 10,2 km reliant Jordán à la pittoresque municipalité d'Aratoca. Le sentier traverse des forêts de nuages et offre des vues spectaculaires sur les montagnes de Santander. Idéal pour l'observation des oiseaux et profiter de la nature dans son état le plus pur.",
                },
                "distancia_km": 10.2,
                "duracion_horas": 3.5,
                "dificultad_i18n": {
                    "es": "Moderado",
                    "en": "Moderate",
                    "fr": "Modéré",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/07_jordan-aratoca/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/07_jordan-aratoca/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/07_jordan-aratoca/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
            {
                "orden": 7,
                "nombre_i18n": {
                    "es": "Camino Aratoca - San Miguel",
                    "en": "Aratoca - San Miguel Trail",
                    "fr": "Sentier Aratoca - San Miguel",
                },
                "descripcion_i18n": {
                    "es": "Una ruta de 8.5 km que conecta Aratoca con San Miguel. El sendero serpentea a través de valles agrícolas y bosques nativos, ofreciendo una experiencia auténtica de la vida rural santandereana. Perfecto para quienes buscan tranquilidad y contacto con la cultura local.",
                    "en": "An 8.5 km route connecting Aratoca with San Miguel. The trail winds through agricultural valleys and native forests, offering an authentic experience of rural Santander life. Perfect for those seeking tranquility and contact with local culture.",
                    "fr": "Un parcours de 8,5 km reliant Aratoca à San Miguel. Le sentier serpente à travers des vallées agricoles et des forêts indigènes, offrant une expérience authentique de la vie rurale de Santander. Parfait pour ceux qui recherchent la tranquillité et le contact avec la culture locale.",
                },
                "distancia_km": 8.5,
                "duracion_horas": 2.5,
                "dificultad_i18n": {
                    "es": "Facil",
                    "en": "Easy",
                    "fr": "Facile",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/08_aratoca-sanmiguel/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/08_aratoca-sanmiguel/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/08_aratoca-sanmiguel/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
            {
                "orden": 8, 
                "nombre_i18n": {
                    "es": "Camino San Miguel - Cepitá",
                    "en": "San Miguel - Cepitá Trail",
                    "fr": "Sentier San Miguel - Cepitá",
                },
                "descripcion_i18n": {
                    "es": "Una ruta de 11.5 km que conecta San Miguel con Cepitá. El sendero serpentea a través de valles agrícolas y bosques nativos, ofreciendo una experiencia auténtica de la vida rural santandereana. Dificultad moderada con algunos tramos empinados.",
                    "en": "An 11.5 km route connecting San Miguel with Cepitá. The trail winds through agricultural valleys and native forests, offering an authentic experience of rural Santander life. Moderate difficulty with some steep sections.",
                    "fr": "Un parcours de 11,5 km reliant San Miguel à Cepitá. Le sentier serpente à travers des vallées agricoles et des forêts indigènes, offrant une expérience authentique de la vie rurale de Santander. Difficulté modérée avec quelques sections raides.",
                },
                "distancia_km": 11.5,
                "duracion_horas": 4.0,
                "dificultad_i18n": {
                    "es": "Moderado",
                    "en": "Moderate",
                    "fr": "Modéré",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/11_sanmiguel-cepita/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/11_sanmiguel-cepita/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/11_sanmiguel-cepita/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
            {
                "orden": 9,
                "nombre_i18n": {
                    "es": "Camino San Miguel - La Laguna",
                    "en": "San Miguel - La Laguna Trail",
                    "fr": "Sentier San Miguel - La Laguna",
                },
                "descripcion_i18n": {
                    "es": "Un recorrido tranquilo de 8.5 km entre San Miguel y La Laguna. Este camino relativamente plano atraviesa zonas rurales con cultivos tradicionales y pequeñas fincas. Perfecto para excursionistas que buscan una caminata relajada con contacto cultural.",
                    "en": "A peaceful 8.5 km journey between San Miguel and La Laguna. This relatively flat trail crosses rural areas with traditional crops and small farms. Perfect for hikers seeking a relaxed walk with cultural contact.",
                    "fr": "Un parcours paisible de 8,5 km entre San Miguel et La Laguna. Ce sentier relativement plat traverse des zones rurales avec des cultures traditionnelles et de petites fermes. Parfait pour les randonneurs cherchant une promenade détendue avec contact culturel.",
                },
                "distancia_km": 8.5,
                "duracion_horas": 2.5,
                "dificultad_i18n": {
                    "es": "Facil",
                    "en": "Easy",
                    "fr": "Facile",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/09_sanmiguel-laguna/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/09_sanmiguel-laguna/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/09_sanmiguel-laguna/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
            {
                "orden": 10,
                "nombre_i18n": {
                    "es": "Camino La Laguna - Molagavita",
                    "en": "La Laguna - Molagavita Trail",
                    "fr": "Sentier La Laguna - Molagavita",
                },
                "descripcion_i18n": {
                    "es": "Una ruta desafiante de 16.8 km que conecta La Laguna con Molagavita. El sendero ofrece vistas del paisaje montañoso y atraviesa bosques andinos. Un recorrido exigente que recompensa con paisajes espectaculares y la satisfacción del logro.",
                    "en": "A challenging 16.8 km route connecting La Laguna with Molagavita. The trail offers views of mountainous landscapes and crosses Andean forests. A demanding journey that rewards with spectacular scenery and the satisfaction of achievement.",
                    "fr": "Un parcours difficile de 16,8 km reliant La Laguna à Molagavita. Le sentier offre des vues sur les paysages montagneux et traverse des forêts andines. Un voyage exigeant qui récompense par des paysages spectaculaires et la satisfaction de l'accomplissement.",
                },
                "distancia_km": 16.8,
                "duracion_horas": 6.5,
                "dificultad_i18n": {
                    "es": "Dificil",
                    "en": "Hard",
                    "fr": "Difficile",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/10_laguna-molagavita/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/10_laguna-molagavita/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/10_laguna-molagavita/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
            {
                "orden": 11,
                "nombre_i18n": {
                    "es": "Camino Cepitá - Pescadero",
                    "en": "Cepitá - Pescadero Trail",
                    "fr": "Sentier Cepitá - Pescadero",
                },
                "descripcion_i18n": {
                    "es": "Un recorrido tranquilo de 8.5 km entre Cepitá y Pescadero, siguiendo antiguos caminos de herradura. Este camino relativamente plano atraviesa zonas rurales con cultivos tradicionales y pequeñas fincas. Perfecto para excursionistas que buscan una caminata relajada.",
                    "en": "A peaceful 8.5 km journey between Cepitá and Pescadero, following ancient bridle paths. This relatively flat trail crosses rural areas with traditional crops and small farms. Perfect for hikers seeking a relaxed walk.",
                    "fr": "Un parcours paisible de 8,5 km entre Cepitá et Pescadero, suivant d'anciens chemins muletiers. Ce sentier relativement plat traverse des zones rurales avec des cultures traditionnelles et de petites fermes. Parfait pour les randonneurs cherchant une promenade détendue.",
                },
                "distancia_km": 8.5,
                "duracion_horas": 2.5,
                "dificultad_i18n": {
                    "es": "Facil",
                    "en": "Easy",
                    "fr": "Facile",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/12_cepita-pescadero/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/12_cepita-pescadero/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/12_cepita-pescadero/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
            {
                "orden": 12,
                "nombre_i18n": {
                    "es": "Camino Pescadero - Mesa de Los Santos",
                    "en": "Pescadero - Mesa de Los Santos Trail",
                    "fr": "Sentier Pescadero - Mesa de Los Santos",
                },
                "descripcion_i18n": {
                    "es": "Un ascenso desafiante de 16.8 km desde Pescadero hasta la Mesa de Los Santos. Este camino gana considerable elevación, ofreciendo vistas panorámicas cada vez más impresionantes del Cañón del Chicamocha. Recomendado iniciar temprano para evitar el sol del mediodía.",
                    "en": "A challenging 16.8 km ascent from Pescadero to Mesa de Los Santos. This trail gains considerable elevation, offering increasingly impressive panoramic views of the Chicamocha Canyon. Recommended to start early to avoid midday sun.",
                    "fr": "Une ascension difficile de 16,8 km de Pescadero à Mesa de Los Santos. Ce sentier gagne une élévation considérable, offrant des vues panoramiques de plus en plus impressionnantes du Canyon de Chicamocha. Recommandé de commencer tôt pour éviter le soleil de midi.",
                },
                "distancia_km": 16.8,
                "duracion_horas": 6.5,
                "dificultad_i18n": {
                    "es": "Dificil",
                    "en": "Hard",
                    "fr": "Difficile",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/13_pescadero-mesa/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/13_pescadero-mesa/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/13_pescadero-mesa/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
            {
                "orden": 13,
                "nombre_i18n": {
                    "es": "Camino Los Santos - Jordán",
                    "en": "Los Santos - Jordán Trail",
                    "fr": "Sentier Los Santos - Jordán",
                },
                "descripcion_i18n": {
                    "es": "Una travesía de 18.2 km que conecta Mesa de Los Santos con Jordán. Este camino histórico ofrece vistas panorámicas del Cañón del Chicamocha y los valles circundantes. Un desafío gratificante que cierra el circuito de los Caminos Reales con paisajes diversos.",
                    "en": "An 18.2 km journey connecting Mesa de Los Santos with Jordán. This historic trail offers panoramic views of the Chicamocha Canyon and surrounding valleys. A rewarding challenge that closes the Royal Roads circuit with diverse landscapes.",
                    "fr": "Une traversée de 18,2 km reliant Mesa de Los Santos à Jordán. Ce sentier historique offre des vues panoramiques sur le Canyon de Chicamocha et les vallées environnantes. Un défi gratifiant qui ferme le circuit des Chemins Royaux avec des paysages diversifiés.",
                },
                "distancia_km": 18.2,
                "duracion_horas": 6.0,
                "dificultad_i18n": {
                    "es": "Dificil",
                    "en": "Hard",
                    "fr": "Difficile",
                },
                "imagenes": [
                    {
                        "imagen_url": "/media/rutas/06_jordan-santos/banner.png",
                        "orden": 0,
                    },
                    {
                        "imagen_url": "/media/rutas/06_jordan-santos/mapa.png",
                        "orden": 1,
                    },
                    {
                        "imagen_url": "/media/rutas/06_jordan-santos/elevacion.png",
                        "orden": 2,
                    },
                ],
            },
        ]

        created_count = 0

        for route_data in routes_data:
            nombre_es = route_data["nombre_i18n"]["es"]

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

        self.stdout.write(self.style.SUCCESS("\n" + "=" * 50))
        self.stdout.write(
            self.style.SUCCESS(f"✓ Created: {created_count} routes")
        )
        self.stdout.write(self.style.SUCCESS("=" * 50 + "\n"))

        # Automatically import trails unless --skip-trails is specified
        if not options.get('skip_trails', False):
            self._import_trails(options['kmz_path'])

        self.stdout.write(
            self.style.WARNING(
                "📸 Important: Place per-route images using slugs (13 routes total):\n"
                "   Each needs: banner.png (cover), mapa.png, elevacion.png\n"
                "   Example: backend/media/rutas/03guane_barichara/banner.png\n"
                "   Served at: http://127.0.0.1:8000/media/rutas/.../banner.png\n"
            )
        )

    def _import_trails(self, kmz_path):
        """Import trails from KMZ file and assign to routes"""
        self.stdout.write(self.style.SUCCESS("\n" + "=" * 60))
        self.stdout.write(self.style.SUCCESS(f"   IMPORTING TRAILS FROM KMZ"))
        self.stdout.write(self.style.SUCCESS("=" * 60))
        self.stdout.write(self.style.SUCCESS(f"Path: {kmz_path}\n"))

        # Check if file exists
        kmz_file = Path(kmz_path)
        if not kmz_file.exists():
            self.stdout.write(
                self.style.ERROR(f"❌ KMZ file not found: {kmz_path}")
            )
            self.stdout.write(
                self.style.WARNING("⚠️  Routes created without trail coordinates.")
            )
            self.stdout.write(
                self.style.WARNING(f"   Run manually: python manage.py import_trails {kmz_path}\n")
            )
            return

        try:
            # Extract trails from KMZ
            trails = self._extract_trails_from_kmz(kmz_path)
            
            if not trails:
                self.stdout.write(self.style.ERROR("❌ No trails found in KMZ file"))
                return
            
            self.stdout.write(self.style.SUCCESS(f"✓ Found {len(trails)} trails in KMZ\n"))
            
            # Get all routes ordered by orden
            routes = Ruta.objects.all().order_by('orden')
            
            # Assign trails to routes based on orden
            updated_count = 0
            for i, route in enumerate(routes):
                if i < len(trails):
                    route.trail_coordinates = trails[i]
                    route.save(update_fields=['trail_coordinates'])
                    
                    points_count = len(trails[i])
                    self.stdout.write(
                        self.style.SUCCESS(
                            f"✓ Route {route.orden}: {route.nombre} → {points_count} coordinates"
                        )
                    )
                    updated_count += 1
                else:
                    self.stdout.write(
                        self.style.WARNING(
                            f"⚠ Route {route.orden}: {route.nombre} → No trail available"
                        )
                    )
            
            self.stdout.write(self.style.SUCCESS(f"\n{'=' * 60}"))
            self.stdout.write(self.style.SUCCESS(f"✓ Updated {updated_count} routes with trail data"))
            self.stdout.write(self.style.SUCCESS(f"{'=' * 60}\n"))
            
        except Exception as e:
            self.stdout.write(self.style.ERROR(f"❌ Error importing trails: {str(e)}"))
            self.stdout.write(
                self.style.WARNING(f"   Run manually: python manage.py import_trails {kmz_path}\n")
            )

    def _extract_trails_from_kmz(self, kmz_path):
        """Extract trail coordinates from KMZ file"""
        trails = []
        
        with zipfile.ZipFile(kmz_path, 'r') as kmz:
            # Find the KML file inside the KMZ
            kml_files = [f for f in kmz.namelist() if f.endswith('.kml')]
            
            if not kml_files:
                raise ValueError("No KML file found in KMZ")
            
            # Parse the first KML file
            with kmz.open(kml_files[0]) as kml_file:
                tree = ET.parse(kml_file)
                root = tree.getroot()
                
                # Handle XML namespaces
                ns = {'kml': 'http://www.opengis.net/kml/2.2'}
                
                # Find all Placemarks
                for placemark in root.findall('.//kml:Placemark', ns):
                    # Look for LineString or MultiGeometry containing LineStrings
                    multi_geometry = placemark.find('.//kml:MultiGeometry', ns)
                    
                    if multi_geometry:
                        # Handle MultiGeometry - extract each LineString as separate trail
                        for linestring in multi_geometry.findall('.//kml:LineString', ns):
                            coords = self._parse_coordinates(linestring, ns)
                            if coords:
                                trails.append(coords)
                    else:
                        # Single LineString
                        linestring = placemark.find('.//kml:LineString', ns)
                        if linestring:
                            coords = self._parse_coordinates(linestring, ns)
                            if coords:
                                trails.append(coords)
        
        return trails
    
    def _parse_coordinates(self, linestring, ns):
        """Parse coordinates from LineString element"""
        coordinates_elem = linestring.find('kml:coordinates', ns)
        if coordinates_elem is None or not coordinates_elem.text:
            return []
        
        coords_text = coordinates_elem.text.strip()
        coordinates = []
        
        for coord_str in coords_text.split():
            parts = coord_str.strip().split(',')
            if len(parts) >= 2:
                try:
                    lng = float(parts[0])
                    lat = float(parts[1])
                    coordinates.append([lat, lng])
                except ValueError:
                    continue
        
        return coordinates

