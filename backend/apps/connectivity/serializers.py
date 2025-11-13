"""
Serializers for Connectivity app
"""
from rest_framework import serializers
from .models import DatoConectividadOficial


class DatoConectividadOficialSerializer(serializers.ModelSerializer):
    """Serializer for connectivity data"""

    class Meta:
        model = DatoConectividadOficial
        fields = [
            "latitud",
            "longitud",
            "operador",
            "nivel_senal",
            "tecnologia",
        ]

