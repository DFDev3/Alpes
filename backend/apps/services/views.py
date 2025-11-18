"""
Views for Services app
"""
import math
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from django.db.models import Q
from django.shortcuts import get_object_or_404
from drf_spectacular.utils import extend_schema, OpenApiResponse, OpenApiExample
from .models import Servicio
from .serializers import ServicioSerializer, ServicioSearchSerializer


def haversine_distance(lat1, lon1, lat2, lon2):
    """Calculate distance between two points using Haversine formula"""
    R = 6371  # Earth radius in kilometers
    dlat = math.radians(lat2 - lat1)
    dlon = math.radians(lon2 - lon1)
    a = (
        math.sin(dlat / 2) ** 2
        + math.cos(math.radians(lat1))
        * math.cos(math.radians(lat2))
        * math.sin(dlon / 2) ** 2
    )
    c = 2 * math.asin(math.sqrt(a))
    return R * c


@extend_schema(
    tags=["Servicios"],
    summary="Search Services",
    description="Search services by type and proximity to a specific location.",
    parameters=[
        {
            "name": "tipo",
            "in": "query",
            "description": "Filter services by type",
            "schema": {
                "type": "string",
                "enum": ["POLICIA", "HOSPITAL", "BOMBEROS", "RESTAURANTE", "HOTEL"],
            },
        },
        {
            "name": "cerca_de_lat",
            "in": "query",
            "description": "Latitude for proximity search",
            "schema": {"type": "number"},
        },
        {
            "name": "cerca_de_lng",
            "in": "query",
            "description": "Longitude for proximity search",
            "schema": {"type": "number"},
        },
        {
            "name": "radio_km",
            "in": "query",
            "description": "Search radius in kilometers (default: 5)",
            "schema": {"type": "number", "default": 5},
        },
    ],
    responses={
        200: OpenApiResponse(
            description="Services retrieved successfully with distance",
            response=ServicioSearchSerializer(many=True),
            examples=[
                OpenApiExample(
                    "Services Search Results with i18n",
                    value=[
                        {
                            "servicio_id": "660f9511-f40c-52e5-b827-557766551112",
                            "nombre_i18n": {
                                "es": "Restaurante La Montaña",
                                "en": "Restaurant La Montaña",
                                "fr": "Restaurant La Montaña"
                            },
                            "tipo_servicio": "RESTAURANTE",
                            "telefono": "+57 1 3456789",
                            "enlace_web": "https://restaurantelamontana.com",
                            "latitud": 6.5445,
                            "longitud": -73.1245,
                            "distancia_km": 0.5
                        },
                        {
                            "servicio_id": "660f9511-f40c-52e5-b827-557766551111",
                            "nombre_i18n": {
                                "es": "Hotel Los Andes",
                                "en": "Hotel Los Andes",
                                "fr": "Hôtel Los Andes"
                            },
                            "tipo_servicio": "HOTEL",
                            "telefono": "+57 1 2345678",
                            "enlace_web": "https://hotelslosandes.com",
                            "latitud": 6.5432,
                            "longitud": -73.1234,
                            "distancia_km": 2.3
                        }
                    ],
                ),
            ],
        ),
        400: OpenApiResponse(description="Invalid coordinates provided"),
    },
)
@api_view(["GET"])
@permission_classes([AllowAny])
def buscar_servicios(request):
    """GET /api/v1/servicios/buscar - Search services by type and proximity
    
    Search for services near a specific location or by type.
    Returns services sorted by distance when coordinates are provided.
    
    **Query Parameters:**
    - `tipo`: Filter by service type (POLICIA, HOSPITAL, BOMBEROS, RESTAURANTE, HOTEL) (optional)
    - `cerca_de_lat`: Latitude for proximity search (optional)
    - `cerca_de_lng`: Longitude for proximity search (optional)
    - `radio_km`: Search radius in kilometers (default: 5) (optional)
    
    **Authentication:** Not required (public endpoint)
    """
    tipo = request.query_params.get("tipo")
    cerca_de_lat = request.query_params.get("cerca_de_lat")
    cerca_de_lng = request.query_params.get("cerca_de_lng")
    radio_km = float(request.query_params.get("radio_km", 5))

    queryset = Servicio.objects.all()

    # Filter by type if provided
    if tipo:
        queryset = queryset.filter(tipo_servicio=tipo)

    # Filter by proximity if coordinates provided
    if cerca_de_lat and cerca_de_lng:
        try:
            lat = float(cerca_de_lat)
            lng = float(cerca_de_lng)

            # Calculate distance for each service
            servicios_con_distancia = []
            for servicio in queryset:
                distancia = haversine_distance(
                    lat, lng, float(servicio.latitud), float(servicio.longitud)
                )
                if distancia <= radio_km:
                    servicios_con_distancia.append((servicio, distancia))

            # Sort by distance
            servicios_con_distancia.sort(key=lambda x: x[1])

            # Serialize with distance
            serializer = ServicioSearchSerializer(
                [s[0] for s in servicios_con_distancia], many=True
            )
            data = serializer.data
            for i, (servicio, distancia) in enumerate(servicios_con_distancia):
                data[i]["distancia_km"] = round(distancia, 2)

            return Response(data)
        except ValueError:
            return Response(
                {"error": "Invalid coordinates"}, status=status.HTTP_400_BAD_REQUEST
            )

    # If no coordinates, return all matching services
    serializer = ServicioSearchSerializer(queryset, many=True)
    # Set distancia_km to None when not calculated
    data = serializer.data
    for item in data:
        item["distancia_km"] = None

    return Response(data)


@extend_schema(
    tags=["Servicios"],
    summary="List Services",
    description="Retrieve a list of services. Can be filtered by route and type.",
    parameters=[
        {
            "name": "ruta_id",
            "in": "query",
            "description": "Filter services by route ID",
            "schema": {"type": "string", "format": "uuid"},
        },
        {
            "name": "tipo",
            "in": "query",
            "description": "Filter services by type",
            "schema": {
                "type": "string",
                "enum": ["POLICIA", "HOSPITAL", "BOMBEROS", "RESTAURANTE", "HOTEL"],
            },
        },
    ],
    responses={
        200: OpenApiResponse(
            description="Services retrieved successfully",
            response=ServicioSerializer(many=True),
            examples=[
                OpenApiExample(
                    "Services List",
                    value=[
                        {
                            "servicio_id": "660f9511-f40c-52e5-b827-557766551111",
                            "nombre_i18n": {
                                "es": "Hotel Los Andes",
                                "en": "Hotel Los Andes",
                                "fr": "Hôtel Los Andes"
                            },
                            "tipo_servicio": "HOTEL",
                            "telefono": "+57 1 2345678",
                            "enlace_web": "https://hotelslosandes.com",
                            "latitud": 6.5432,
                            "longitud": -73.1234
                        },
                        {
                            "servicio_id": "660f9511-f40c-52e5-b827-557766551112",
                            "nombre_i18n": {
                                "es": "Restaurante La Montaña",
                                "en": "Restaurant La Montaña",
                                "fr": "Restaurant La Montaña"
                            },
                            "tipo_servicio": "RESTAURANTE",
                            "telefono": "+57 1 3456789",
                            "enlace_web": "https://restaurantelamontana.com",
                            "latitud": 6.5445,
                            "longitud": -73.1245
                        }
                    ],
                ),
            ],
        ),
    },
)
@api_view(["GET"])
@permission_classes([AllowAny])
def listar_servicios(request):
    """GET /api/v1/servicios - List all services
    
    Returns a list of services with optional filtering by route and type.
    
    **Query Parameters:**
    - `ruta_id`: Filter services by route UUID (optional)
    - `tipo`: Filter services by type (POLICIA, HOSPITAL, BOMBEROS, RESTAURANTE, HOTEL) (optional)
    
    **Authentication:** Not required (public endpoint)
    """
    queryset = Servicio.objects.all()
    
    ruta_id = request.query_params.get("ruta_id")
    if ruta_id:
        queryset = queryset.filter(ruta_id=ruta_id)
    
    tipo = request.query_params.get("tipo")
    if tipo:
        queryset = queryset.filter(tipo_servicio=tipo)
    
    serializer = ServicioSerializer(queryset, many=True)
    return Response(serializer.data)


@extend_schema(
    tags=["Servicios"],
    summary="Get Service Details",
    description="Retrieve detailed information about a specific service.",
    responses={
        200: OpenApiResponse(
            description="Service details retrieved successfully",
            response=ServicioSerializer,
            examples=[
                OpenApiExample(
                    "Service Details with i18n",
                    value={
                        "servicio_id": "660f9511-f40c-52e5-b827-557766551111",
                        "nombre_i18n": {
                            "es": "Hospital Central de Montaña",
                            "en": "Central Mountain Hospital",
                            "fr": "Hôpital Central de Montagne"
                        },
                        "tipo_servicio": "HOSPITAL",
                        "telefono": "+57 1 5555555",
                        "enlace_web": "https://hospitalcentral.com",
                        "latitud": 6.5500,
                        "longitud": -73.1300
                    },
                ),
            ],
        ),
        404: OpenApiResponse(description="Service not found"),
    },
)
@api_view(["GET"])
@permission_classes([AllowAny])
def obtener_servicio(request, id):
    """GET /api/v1/servicios/:id - Get service details
    
    Returns detailed information about a specific service.
    
    **URL Parameters:**
    - `id`: Service UUID
    
    **Authentication:** Not required (public endpoint)
    """
    servicio = get_object_or_404(Servicio, id=id)
    serializer = ServicioSerializer(servicio)
    return Response(serializer.data)

