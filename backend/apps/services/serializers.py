"""
Serializers for Services app
"""
from rest_framework import serializers
from .models import Servicio


class ServicioSerializer(serializers.ModelSerializer):
    """Serializer for Service"""

    servicio_id = serializers.UUIDField(source="id", read_only=True)

    class Meta:
        model = Servicio
        fields = [
            "servicio_id",
            "nombre_i18n",
            "tipo_servicio",
            "telefono",
            "enlace_web",
            "latitud",
            "longitud",
        ]


class ServicioSearchSerializer(serializers.ModelSerializer):
    """Serializer for service search with distance"""

    servicio_id = serializers.UUIDField(source="id", read_only=True)
    distancia_km = serializers.FloatField(read_only=True)

    class Meta:
        model = Servicio
        fields = [
            "servicio_id",
            "nombre_i18n",
            "tipo_servicio",
            "telefono",
            "enlace_web",
            "latitud",
            "longitud",
            "distancia_km",
        ]

