"""
Views for Experiences app
"""
import json
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from .models import Experiencia, ImagenExperiencia
from .serializers import ExperienciaSerializer, ExperienciaCreateSerializer
from apps.users.models import User


@api_view(["POST"])
@permission_classes([IsAuthenticated])
def crear_experiencia(request):
    """POST /api/v1/experiencias - Create experience with optional images"""
    # Handle multipart/form-data
    if "data" in request.data:
        try:
            data_dict = json.loads(request.data["data"])
        except (json.JSONDecodeError, TypeError):
            return Response(
                {"error": "Invalid JSON in data field"},
                status=status.HTTP_400_BAD_REQUEST,
            )
    else:
        data_dict = request.data

    # Ensure user is a turista
    if request.user.role != User.Role.TURISTA:
        return Response(
            {"error": "Only tourists can create experiences"},
            status=status.HTTP_403_FORBIDDEN,
        )

    serializer = ExperienciaCreateSerializer(
        data=data_dict, context={"request": request}
    )
    if serializer.is_valid():
        experiencia = serializer.save()

        # Handle image uploads
        imagenes = request.FILES.getlist("imagenes", [])
        imagen_urls = []
        for imagen in imagenes:
            # In a real implementation, upload to storage service (S3, etc.)
            # For now, we'll store a placeholder URL
            imagen_experiencia = ImagenExperiencia.objects.create(
                experiencia=experiencia,
                imagen_url=f"/media/experiencias/{experiencia.id}/{imagen.name}",
            )
            imagen_urls.append({"imagen_url": imagen_experiencia.imagen_url})

        response_serializer = ExperienciaSerializer(experiencia)
        response_data = response_serializer.data
        response_data["imagenes"] = imagen_urls
        return Response(response_data, status=status.HTTP_201_CREATED)

    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

