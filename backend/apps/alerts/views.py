"""
Views for Alerts app
"""
import json
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.shortcuts import get_object_or_404
from .models import Alerta, ImagenAlerta
from .serializers import AlertaSerializer, AlertaCreateSerializer
from apps.users.models import User


@api_view(["POST"])
@permission_classes([IsAuthenticated])
def crear_alerta(request):
    """POST /api/v1/alertas - Create alert with optional images"""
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
            {"error": "Only tourists can create alerts"},
            status=status.HTTP_403_FORBIDDEN,
        )

    serializer = AlertaCreateSerializer(
        data=data_dict, context={"request": request}
    )
    if serializer.is_valid():
        alerta = serializer.save()

        # Handle image uploads
        imagenes = request.FILES.getlist("imagenes", [])
        imagen_urls = []
        for imagen in imagenes:
            # In a real implementation, upload to storage service (S3, etc.)
            # For now, we'll store a placeholder URL
            imagen_alerta = ImagenAlerta.objects.create(
                alerta=alerta,
                imagen_url=f"/media/alertas/{alerta.id}/{imagen.name}",
            )
            imagen_urls.append({"imagen_url": imagen_alerta.imagen_url})

        response_serializer = AlertaSerializer(alerta)
        response_data = response_serializer.data
        response_data["imagenes"] = imagen_urls
        return Response(response_data, status=status.HTTP_201_CREATED)

    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


@api_view(["DELETE"])
@permission_classes([IsAuthenticated])
def eliminar_alerta(request, id):
    """DELETE /api/v1/alertas/:id - Delete alert"""
    alerta = get_object_or_404(Alerta, id=id)

    # Check permissions: owner or admin
    is_owner = alerta.turista == request.user
    is_admin = request.user.role in [User.Role.SUPER_ADMIN, User.Role.ADMIN_LOCAL]

    if not (is_owner or is_admin):
        return Response(
            {"error": "Permission denied"}, status=status.HTTP_403_FORBIDDEN
        )

    alerta.delete()
    return Response(status=status.HTTP_204_NO_CONTENT)

