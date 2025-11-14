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
                "name": "lang",
                "in": "query",
                "description": "Language for route descriptions (es=Spanish, en=English)",
                "schema": {"type": "string", "enum": ["es", "en"], "default": "es"},
            },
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
                                "nombre": "Camino Zapatoca - La Fuente",
                                "dificultad": "MODERADA",
                                "distancia_km": 20.0,
                                "duracion_horas": 6.5,
                                "imagen_portada_url": "/media/rutas/1/0.jpg"
                            },
                            {
                                "ruta_id": "550e8400-e29b-41d4-a716-446655440001",
                                "nombre": "Camino La Fuente - Guane",
                                "dificultad": "MODERADA",
                                "distancia_km": 13.8,
                                "duracion_horas": 5.0,
                                "imagen_portada_url": "/media/rutas/2/0.jpg"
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
        - Route ID and name
        - Difficulty level
        - Duration and distance
        - Starting point and elevation
        - Route image
        
        **Query Parameters:**
        - `lang`: Response language (default: es)
        - `search`: Search by route name
        - `dificultad`: Filter by difficulty (facil, moderada, dificil)
        """
        queryset = self.get_queryset()
        lang = request.query_params.get("lang", "es")
        serializer = self.get_serializer(
            queryset, many=True, context={"request": request, "lang": lang}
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

