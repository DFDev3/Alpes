"""
Views for Alerts app - User-reported alerts management
"""
import json
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from drf_spectacular.utils import extend_schema, OpenApiResponse
from django.shortcuts import get_object_or_404
from .models import Alerta, ImagenAlerta
from .serializers import AlertaSerializer, AlertaCreateSerializer
from apps.users.models import User


@extend_schema(
    tags=["Alerts"],
    summary="Create Safety Alert",
    description="Report a safety alert or incident on a hiking route. Only tourists can create alerts.",
    request=AlertaCreateSerializer,
    responses={
        201: OpenApiResponse(
            description="Alert created successfully",
            response=AlertaSerializer,
        ),
        400: OpenApiResponse(description="Invalid input data"),
        403: OpenApiResponse(description="Only tourists can create alerts"),
        401: OpenApiResponse(description="User not authenticated"),
    },
)
@api_view(["POST"])
@permission_classes([IsAuthenticated])
def crear_alerta(request):
    """Create a new safety alert on a hiking route.
    
    Allows tourists to report safety concerns, hazards, or incidents on hiking routes.
    
    **Request Format:**
    - Use multipart/form-data for file uploads
    - Send route details and alert information as JSON in `data` field
    - Upload images using `imagenes` field (multiple files supported)
    
    **Request Body:**
    - `data`: JSON object containing:
      - `ruta_id`: UUID of the affected route
      - `tipo`: Alert type (accidente, resbaladizo, congestionado, cerrado, otro)
      - `descripcion`: Detailed alert description
      - `latitud`: Latitude coordinate
      - `longitud`: Longitude coordinate
    - `imagenes`: Image files (optional, max 5 images)
    
    **Response:**
    Returns the created alert with:
    - Alert ID
    - Route information
    - Alert status (pendiente, verificada, resuelta)
    - Created timestamp
    - Associated images
    
    **Authentication:** Required (Bearer token, must be TURISTA role)
    """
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


@extend_schema(
    tags=["Alerts"],
    summary="Delete Alert",
    description="Delete a safety alert. Only the alert creator or admins can delete alerts.",
    responses={
        204: OpenApiResponse(description="Alert deleted successfully"),
        403: OpenApiResponse(description="Permission denied"),
        404: OpenApiResponse(description="Alert not found"),
        401: OpenApiResponse(description="User not authenticated"),
    },
)
@api_view(["DELETE"])
@permission_classes([IsAuthenticated])
def eliminar_alerta(request, id):
    """Delete a safety alert.
    
    Allows the alert creator or administrators to remove an alert from the system.
    
    **Permissions:**
    - Alert creator can delete their own alerts
    - SUPER_ADMIN and ADMIN_LOCAL can delete any alert
    
    **URL Parameters:**
    - `id`: Alert UUID to delete
    
    **Authentication:** Required (Bearer token)
    """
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

