"""
Serializers for Alerts app
"""
from rest_framework import serializers
from .models import Alerta, ImagenAlerta


class ImagenAlertaSerializer(serializers.ModelSerializer):
    """Serializer for alert images"""

    class Meta:
        model = ImagenAlerta
        fields = ["imagen_url"]


class AlertaSerializer(serializers.ModelSerializer):
    """Serializer for Alert"""

    alerta_id = serializers.UUIDField(source="id", read_only=True)
    imagenes = ImagenAlertaSerializer(many=True, read_only=True)
    fecha_creacion = serializers.DateTimeField(source="created_at", read_only=True)

    estado_alerta = serializers.CharField(read_only=True)

    class Meta:
        model = Alerta
        fields = [
            "alerta_id",
            "tipo_alerta",
            "descripcion_texto",
            "latitud",
            "longitud",
            "fecha_creacion",
            "imagenes",
            "estado_alerta",
        ]


class AlertaCreateSerializer(serializers.ModelSerializer):
    """Serializer for creating alerts"""

    class Meta:
        model = Alerta
        fields = [
            "ruta_id",
            "tipo_alerta",
            "descripcion_texto",
            "latitud",
            "longitud",
            "fecha_creacion_local",
        ]

    ruta_id = serializers.UUIDField(write_only=True)

    def create(self, validated_data):
        ruta_id = validated_data.pop("ruta_id")
        from apps.routes.models import Ruta

        ruta = Ruta.objects.get(id=ruta_id)
        validated_data["ruta"] = ruta
        validated_data["turista"] = self.context["request"].user
        return super().create(validated_data)


class AlertaUpdateSerializer(serializers.ModelSerializer):
    """Serializer for updating alerts"""

    class Meta:
        model = Alerta
        fields = [
            "tipo_alerta",
            "descripcion_texto",
            "latitud",
            "longitud",
            "fecha_creacion_local",
        ]


class AlertaAdminSerializer(serializers.ModelSerializer):
    """Serializer for admin alert list"""

    alerta_id = serializers.UUIDField(source="id", read_only=True)
    ruta_nombre = serializers.CharField(source="ruta.nombre", read_only=True)
    turista_nombre = serializers.CharField(source="turista.get_full_name", read_only=True)
    fecha_creacion = serializers.DateTimeField(source="created_at", read_only=True)

    class Meta:
        model = Alerta
        fields = [
            "alerta_id",
            "ruta_nombre",
            "turista_nombre",
            "tipo_alerta",
            "descripcion_texto",
            "estado_alerta",
            "fecha_creacion",
        ]

