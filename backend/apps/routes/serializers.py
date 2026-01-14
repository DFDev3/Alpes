"""
Serializers for Routes app
"""
from rest_framework import serializers  # type: ignore
from .models import Ruta, ImagenRuta
from .kmz_parser import parse_kmz_file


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
            "municipio_origen",
            "municipio_destino",
            "imagen_portada_url",
            "trail_coordinates",
        ]

    def get_imagen_portada_url(self, obj):
        """Get the banner image URL with full domain"""
        portada = obj.imagenes.filter(orden=0).first()
        if portada:
            request = self.context.get('request')
            if request and portada.imagen_url:
                # Build full URL if it's a relative path
                if portada.imagen_url.startswith('/'):
                    return request.build_absolute_uri(portada.imagen_url)
                return portada.imagen_url
            return portada.imagen_url
        primera_imagen = obj.imagenes.first()
        if primera_imagen:
            request = self.context.get('request')
            if request and primera_imagen.imagen_url:
                if primera_imagen.imagen_url.startswith('/'):
                    return request.build_absolute_uri(primera_imagen.imagen_url)
                return primera_imagen.imagen_url
            return primera_imagen.imagen_url
        return None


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
            "municipio_origen",
            "municipio_destino",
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


class RutaAdminCreateSerializer(serializers.ModelSerializer):
    """Serializer for creating/updating routes with KMZ upload support"""

    kmz_file = serializers.FileField(write_only=True, required=False, allow_null=True)
    banner_image = serializers.ImageField(write_only=True, required=False, allow_null=True)
    mapa_image = serializers.ImageField(write_only=True, required=False, allow_null=True)
    elevacion_image = serializers.ImageField(write_only=True, required=False, allow_null=True)
    imagenes = ImagenRutaSerializer(many=True, required=False)

    class Meta:
        model = Ruta
        fields = [
            "id",
            "orden",
            "municipio_origen",
            "municipio_destino",
            "nombre_i18n",
            "descripcion_i18n",
            "distancia_km",
            "duracion_horas",
            "dificultad_i18n",
            "geofence_polygon",
            "trail_coordinates",
            "kmz_file",
            "banner_image",
            "mapa_image",
            "elevacion_image",
            "imagenes",
        ]
        read_only_fields = ["id", "trail_coordinates"]

    def create(self, validated_data):
        """Create route and parse KMZ if provided"""
        from django.core.files.base import ContentFile
        import os
        
        kmz_file = validated_data.pop("kmz_file", None)
        banner_image = validated_data.pop("banner_image", None)
        mapa_image = validated_data.pop("mapa_image", None)
        elevacion_image = validated_data.pop("elevacion_image", None)
        imagenes_data = validated_data.pop("imagenes", [])

        # Create the route
        ruta = Ruta.objects.create(**validated_data)

        # Process KMZ file if provided
        if kmz_file:
            try:
                coordinates = parse_kmz_file(kmz_file)
                ruta.trail_coordinates = coordinates
                ruta.kmz_file = kmz_file
                ruta.save()
            except ValueError as e:
                # If KMZ parsing fails, delete the route and raise error
                ruta.delete()
                raise serializers.ValidationError({"kmz_file": str(e)})

        # Process images with standardized naming
        image_mappings = [
            (banner_image, "banner.png", 0),
            (mapa_image, "mapa.png", 1),
            (elevacion_image, "elevacion.png", 2),
        ]

        for image_file, standard_name, orden in image_mappings:
            if image_file:
                # Read the file content
                image_content = image_file.read()
                
                # Get file extension from original file
                original_ext = os.path.splitext(image_file.name)[1]
                if not original_ext:
                    original_ext = '.png'
                
                # Create a new file with standardized name
                new_filename = standard_name.replace('.png', original_ext)
                
                # Save to media/rutas/[ruta-id]/
                from django.conf import settings
                ruta_dir = os.path.join(settings.MEDIA_ROOT, 'rutas', str(ruta.id))
                os.makedirs(ruta_dir, exist_ok=True)
                
                file_path = os.path.join(ruta_dir, new_filename)
                with open(file_path, 'wb') as f:
                    f.write(image_content)
                
                # Create ImagenRuta entry with relative URL
                imagen_url = f"/media/rutas/{ruta.id}/{new_filename}"
                ImagenRuta.objects.create(
                    ruta=ruta,
                    imagen_url=imagen_url,
                    orden=orden
                )

        # Create additional images from imagenes field
        for imagen_data in imagenes_data:
            ImagenRuta.objects.create(ruta=ruta, **imagen_data)

        return ruta

    def update(self, instance, validated_data):
        """Update route and reparse KMZ if new file provided"""
        from django.core.files.base import ContentFile
        import os
        
        kmz_file = validated_data.pop("kmz_file", None)
        banner_image = validated_data.pop("banner_image", None)
        mapa_image = validated_data.pop("mapa_image", None)
        elevacion_image = validated_data.pop("elevacion_image", None)
        imagenes_data = validated_data.pop("imagenes", None)

        # Update basic fields
        for attr, value in validated_data.items():
            setattr(instance, attr, value)

        # Process new KMZ file if provided
        if kmz_file:
            try:
                coordinates = parse_kmz_file(kmz_file)
                instance.trail_coordinates = coordinates
                instance.kmz_file = kmz_file
            except ValueError as e:
                raise serializers.ValidationError({"kmz_file": str(e)})

        instance.save()

        # Update images if any provided
        if any([banner_image, mapa_image, elevacion_image]):
            # Process new images with standardized naming
            image_mappings = [
                (banner_image, "banner.png", 0),
                (mapa_image, "mapa.png", 1),
                (elevacion_image, "elevacion.png", 2),
            ]

            for image_file, standard_name, orden in image_mappings:
                if image_file:
                    # Read the file content
                    image_content = image_file.read()
                    
                    # Get file extension
                    original_ext = os.path.splitext(image_file.name)[1]
                    if not original_ext:
                        original_ext = '.png'
                    
                    new_filename = standard_name.replace('.png', original_ext)
                    
                    # Save to media/rutas/[ruta-id]/
                    from django.conf import settings
                    ruta_dir = os.path.join(settings.MEDIA_ROOT, 'rutas', str(instance.id))
                    os.makedirs(ruta_dir, exist_ok=True)
                    
                    file_path = os.path.join(ruta_dir, new_filename)
                    with open(file_path, 'wb') as f:
                        f.write(image_content)
                    
                    # Update or create ImagenRuta entry
                    imagen_url = f"/media/rutas/{instance.id}/{new_filename}"
                    ImagenRuta.objects.update_or_create(
                        ruta=instance,
                        orden=orden,
                        defaults={'imagen_url': imagen_url}
                    )

        # Update additional images if provided
        if imagenes_data is not None:
            # Clear existing additional images (orden >= 3)
            instance.imagenes.filter(orden__gte=3).delete()
            for imagen_data in imagenes_data:
                ImagenRuta.objects.create(ruta=instance, **imagen_data)

        return instance

    def validate_kmz_file(self, value):
        """Validate KMZ/KML file"""
        if value:
            # Check file extension
            if not (value.name.lower().endswith('.kmz') or value.name.lower().endswith('.kml')):
                raise serializers.ValidationError("File must be a .kmz or .kml file")

            # Check file size (max 10MB)
            if value.size > 10 * 1024 * 1024:
                raise serializers.ValidationError("File size must be less than 10MB")

        return value
    
    def validate_banner_image(self, value):
        """Validate banner image"""
        if value and value.size > 5 * 1024 * 1024:
            raise serializers.ValidationError("Image size must be less than 5MB")
        return value
    
    def validate_mapa_image(self, value):
        """Validate mapa image"""
        if value and value.size > 5 * 1024 * 1024:
            raise serializers.ValidationError("Image size must be less than 5MB")
        return value
    
    def validate_elevacion_image(self, value):
        """Validate elevacion image"""
        if value and value.size > 5 * 1024 * 1024:
            raise serializers.ValidationError("Image size must be less than 5MB")
        return value

