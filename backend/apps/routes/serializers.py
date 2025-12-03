"""
Serializers for Routes app
"""
from rest_framework import serializers  # type: ignore
from .models import Ruta, ImagenRuta


class ImagenRutaSerializer(serializers.ModelSerializer):
    """Serializer for route images"""

    class Meta:
        model = ImagenRuta
        fields = ["imagen_url", "orden"]


class RutaListSerializer(serializers.ModelSerializer):
    """Simplified serializer for route list"""

    ruta_id = serializers.UUIDField(source="id", read_only=True)
    imagen_portada_url = serializers.SerializerMethodField()

    class Meta:
        model = Ruta
        fields = [
            "ruta_id",
            "nombre_i18n",
            "dificultad_i18n",
            "distancia_km",
            "duracion_horas",
            "imagen_portada_url",
            "trail_coordinates",
        ]

    def get_imagen_portada_url(self, obj):
        portada = obj.imagenes.filter(orden=0).first()
        if portada:
            return portada.imagen_url
        primera_imagen = obj.imagenes.first()
        return primera_imagen.imagen_url if primera_imagen else None


class RutaDetailSerializer(serializers.ModelSerializer):
    """Detailed serializer for route with all related data"""

    ruta_id = serializers.UUIDField(source="id", read_only=True)
    galeria = ImagenRutaSerializer(source="imagenes", many=True, read_only=True)
    servicios = serializers.SerializerMethodField()
    conectividad = serializers.SerializerMethodField()
    alertas_en_ruta = serializers.SerializerMethodField()

    class Meta:
        model = Ruta
        fields = [
            "ruta_id",
            "nombre_i18n",
            "descripcion_i18n",
            "dificultad_i18n",
            "distancia_km",
            "duracion_horas",
            "geofence_polygon",
            "trail_coordinates",
            "galeria",
            "servicios",
            "conectividad",
            "alertas_en_ruta",
        ]

    def get_servicios(self, obj):
        """Get services for this route"""
        from apps.services.serializers import ServicioSerializer

        servicios = obj.servicios.all()
        return ServicioSerializer(servicios, many=True).data

    def get_conectividad(self, obj):
        """Get connectivity data for this route"""
        from apps.connectivity.serializers import DatoConectividadOficialSerializer

        conectividad = obj.conectividad.all()
        return DatoConectividadOficialSerializer(conectividad, many=True).data

    def get_alertas_en_ruta(self, obj):
        """Get alerts for this route"""
        from apps.alerts.serializers import AlertaSerializer

        alertas = obj.alertas.all()[:10]  # Limit to recent alerts
        return AlertaSerializer(alertas, many=True).data

