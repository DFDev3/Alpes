"""
Views for Services app
"""
import math
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from django.db.models import Q
from .models import Servicio
from .serializers import ServicioSearchSerializer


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


@api_view(["GET"])
@permission_classes([AllowAny])
def buscar_servicios(request):
    """GET /api/v1/servicios/buscar - Search services by type and proximity"""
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

