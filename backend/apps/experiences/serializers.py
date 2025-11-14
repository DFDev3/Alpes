"""
Serializers for Experiences app
"""
from rest_framework import serializers
from .models import Experiencia, ImagenExperiencia


class ImagenExperienciaSerializer(serializers.ModelSerializer):
    """Serializer for experience images"""

    class Meta:
        model = ImagenExperiencia
        fields = ["imagen_url"]


class ExperienciaSerializer(serializers.ModelSerializer):
    """Serializer for Experience"""

    experiencia_id = serializers.UUIDField(source="id", read_only=True)
    imagenes = ImagenExperienciaSerializer(many=True, read_only=True)

    class Meta:
        model = Experiencia
        fields = [
            "experiencia_id",
            "texto_experiencia",
            "calificacion",
            "imagenes",
        ]


class ExperienciaCreateSerializer(serializers.ModelSerializer):
    """Serializer for creating experiences"""

    class Meta:
        model = Experiencia
        fields = [
            "ruta_id",
            "texto_experiencia",
            "calificacion",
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


class ExperienciaUpdateSerializer(serializers.ModelSerializer):
    """Serializer for updating experiences"""

    class Meta:
        model = Experiencia
        fields = [
            "texto_experiencia",
            "calificacion",
            "latitud",
            "longitud",
            "fecha_creacion_local",
        ]


class ExperienciaAdminSerializer(serializers.ModelSerializer):
    """Serializer for admin experience list"""

    experiencia_id = serializers.UUIDField(source="id", read_only=True)
    ruta_nombre = serializers.CharField(source="ruta.nombre", read_only=True)
    turista_nombre = serializers.CharField(source="turista.get_full_name", read_only=True)

    class Meta:
        model = Experiencia
        fields = [
            "experiencia_id",
            "ruta_nombre",
            "turista_nombre",
            "texto_experiencia",
            "calificacion",
            "fecha_creacion",
        ]

