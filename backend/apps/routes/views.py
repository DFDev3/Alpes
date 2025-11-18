"""
Views for Routes app - Hiking routes management
"""
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import AllowAny
from drf_spectacular.utils import extend_schema, OpenApiResponse, OpenApiExample
from django.shortcuts import get_object_or_404
from .models import Ruta
from .serializers import RutaListSerializer, RutaDetailSerializer


class RutaViewSet(viewsets.ReadOnlyModelViewSet):
    """ViewSet for public hiking routes.
    
    Provides read-only access to hiking routes information including:
    - Route listing with filtering and search
    - Route details with services and connectivity information
    - Support for internationalization (Spanish/English)
    
    **Authentication:** Not required
    """

    queryset = Ruta.objects.all()
    permission_classes = [AllowAny]
    pagination_class = None  # Return all routes, no pagination

    def get_serializer_class(self):
        if self.action == "list":
            return RutaListSerializer
        return RutaDetailSerializer

    @extend_schema(
        tags=["Routes"],
        summary="List All Hiking Routes",
        description="Retrieve a complete list of all available hiking routes with basic information.",
        parameters=[
            {
                "name": "search",
                "in": "query",
                "description": "Search routes by name",
                "schema": {"type": "string"},
            },
            {
                "name": "dificultad",
                "in": "query",
                "description": "Filter by difficulty level",
                "schema": {"type": "string", "enum": ["facil", "moderada", "dificil"]},
            },
        ],
        responses={
            200: OpenApiResponse(
                description="Routes retrieved successfully (returns array, not paginated)",
                response=RutaListSerializer(many=True),
                examples=[
                    OpenApiExample(
                        "Routes List",
                        value=[
                            {
                                "ruta_id": "550e8400-e29b-41d4-a716-446655440000",
                                "nombre_i18n": {"es": "Camino Zapatoca - La Fuente", "en": "Path Zapatoca - La Fuente", "fr": "Chemin Zapatoca - La Fuente"},
                                "dificultad_i18n": {"es": "Moderada", "en": "Moderate", "fr": "Modéré"},
                                "distancia_km": 20.0,
                                "duracion_horas": 6.5,
                                "imagen_portada_url": "/media/rutas/zapatoca_fuente/banner.jpg"
                            },
                            {
                                "ruta_id": "550e8400-e29b-41d4-a716-446655440001",
                                "nombre_i18n": {"es": "Camino La Fuente - Guane", "en": "Path La Fuente - Guane", "fr": "Chemin La Fuente - Guane"},
                                "dificultad_i18n": {"es": "Moderada", "en": "Moderate", "fr": "Modéré"},
                                "distancia_km": 13.8,
                                "duracion_horas": 5.0,
                                "imagen_portada_url": "/media/rutas/fuente_guane/banner.jpg"
                            }
                        ],
                    ),
                ],
            ),
        },
    )
    def list(self, request, *args, **kwargs):
        """List all hiking routes.
        
        Returns a complete list of all hiking routes with:
        - Route ID and name (in i18n format with es, en, fr)
        - Difficulty level
        - Duration and distance
        - Route image
        
        **Query Parameters:**
        - `search`: Search by route name
        - `dificultad`: Filter by difficulty (facil, moderada, dificil)
        """
        queryset = self.get_queryset()
        serializer = self.get_serializer(
            queryset, many=True, context={"request": request}
        )
        return Response(serializer.data)

    @extend_schema(
        tags=["Routes"],
        summary="Get Route Details",
        description="Retrieve detailed information about a specific hiking route.",
        responses={
            200: OpenApiResponse(
                description="Route details retrieved successfully",
                response=RutaDetailSerializer,
                examples=[
                    OpenApiExample(
                        "Route Details with i18n",
                        value={
                            "ruta_id": "550e8400-e29b-41d4-a716-446655440000",
                            "nombre_i18n": {
                                "es": "Camino Zapatoca - La Fuente",
                                "en": "Path Zapatoca - La Fuente",
                                "fr": "Chemin Zapatoca - La Fuente"
                            },
                            "descripcion_i18n": {
                                "es": "Ruta clásica de montaña que conecta Zapatoca con La Fuente. Un recorrido moderado ideal para excursionistas con experiencia.",
                                "en": "Classic mountain route connecting Zapatoca to La Fuente. A moderate trek ideal for experienced hikers.",
                                "fr": "Itinéraire classique de montagne reliant Zapatoca à La Fuente. Une randonnée modérée idéale pour les randonneurs expérimentés."
                            },
                            "dificultad_i18n": {
                                "es": "Moderada",
                                "en": "Moderate",
                                "fr": "Modéré"
                            },
                            "distancia_km": 20.0,
                            "duracion_horas": 6.5,
                            "geofence_polygon": {"type": "Polygon", "coordinates": [[[-73.5, 6.5], [-73.4, 6.5], [-73.4, 6.6], [-73.5, 6.6], [-73.5, 6.5]]]},
                            "galeria": [
                                {"imagen_url": "/media/rutas/zapatoca_fuente/banner.jpg", "orden": 0},
                                {"imagen_url": "/media/rutas/zapatoca_fuente/mapa.jpg", "orden": 1},
                                {"imagen_url": "/media/rutas/zapatoca_fuente/elevacion.jpg", "orden": 2}
                            ],
                            "servicios": [],
                            "conectividad": [],
                            "alertas_en_ruta": []
                        },
                    ),
                ],
            ),
            404: OpenApiResponse(description="Route not found"),
        },
    )
    def retrieve(self, request, *args, **kwargs):
        """Get detailed information about a specific hiking route.
        
        Returns comprehensive route information including:
        - Full route description
        - Complete itinerary
        - Weather information
        - Associated services (restaurants, hotels, etc.)
        - Connectivity zones
        - Emergency contacts
        - User experiences and ratings
        
        **URL Parameters:**
        - `id`: Route UUID
        """
        instance = self.get_object()
        serializer = self.get_serializer(instance)
        return Response(serializer.data)

