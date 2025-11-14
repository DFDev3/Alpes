"""
Views for Alerts app - User-reported alerts management
"""
import json
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated, AllowAny
from rest_framework.response import Response
from drf_spectacular.utils import extend_schema, OpenApiResponse
from django.shortcuts import get_object_or_404
from .models import Alerta, ImagenAlerta
from .serializers import (
    AlertaSerializer,
    AlertaCreateSerializer,
    AlertaUpdateSerializer,
)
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
@api_view(["GET", "POST"])
@permission_classes([AllowAny])
def crear_alerta(request):
    """GET/POST /api/v1/alertas - List alerts or create a new one"""
    if request.method == "GET":
        return listar_alertas(request)
    
    # POST - Create a new safety alert on a hiking route
    # Check authentication for POST
    if not request.user.is_authenticated:
        return Response(
            {"error": "Authentication required"},
            status=status.HTTP_401_UNAUTHORIZED,
        )
    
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
    summary="Get, Update, or Delete Alert",
    description="Retrieve, update, or delete a specific alert.",
    request=AlertaUpdateSerializer,
    responses={
        200: OpenApiResponse(
            description="Alert retrieved/updated successfully",
            response=AlertaSerializer,
        ),
        204: OpenApiResponse(description="Alert deleted successfully"),
        404: OpenApiResponse(description="Alert not found"),
        403: OpenApiResponse(description="Permission denied"),
        401: OpenApiResponse(description="User not authenticated"),
    },
)
@api_view(["GET", "PUT", "PATCH", "DELETE"])
@permission_classes([AllowAny])
def eliminar_alerta(request, id):
    """GET/PUT/PATCH/DELETE /api/v1/alertas/:id - Get, update, or delete alert"""
    alerta = get_object_or_404(Alerta, id=id)
    
    if request.method == "GET":
        serializer = AlertaSerializer(alerta)
        return Response(serializer.data)
    
    elif request.method in ["PUT", "PATCH"]:
        # Check authentication
        if not request.user.is_authenticated:
            return Response(
                {"error": "Authentication required"},
                status=status.HTTP_401_UNAUTHORIZED,
            )
        # Check permissions: only owner can update
        if alerta.turista != request.user:
            return Response(
                {"error": "Permission denied. You can only update your own alerts."},
                status=status.HTTP_403_FORBIDDEN,
            )
        
        partial = request.method == "PATCH"
        serializer = AlertaUpdateSerializer(
            alerta, data=request.data, partial=partial
        )
        if serializer.is_valid():
            serializer.save()
            response_serializer = AlertaSerializer(alerta)
            return Response(response_serializer.data)
        
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)
    
    elif request.method == "DELETE":
        # Check permissions: owner or admin
        is_owner = alerta.turista == request.user
        is_admin = request.user.is_authenticated and request.user.role in [
            User.Role.SUPER_ADMIN,
            User.Role.ADMIN_LOCAL,
        ]

        if not (is_owner or is_admin):
            return Response(
                {"error": "Permission denied"}, status=status.HTTP_403_FORBIDDEN
            )

        alerta.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


def listar_alertas(request):
    """GET /api/v1/alertas - List all alerts
    
    Returns a list of alerts with optional filtering by route and status.
    
    **Query Parameters:**
    - `ruta_id`: Filter alerts by route UUID (optional)
    - `estado_alerta`: Filter alerts by status (NUEVA, EN_PROCESO, RESUELTA) (optional)
    
    **Authentication:** Not required (public endpoint)
    """
    queryset = Alerta.objects.all()
    
    ruta_id = request.query_params.get("ruta_id")
    if ruta_id:
        queryset = queryset.filter(ruta_id=ruta_id)
    
    estado_alerta = request.query_params.get("estado_alerta")
    if estado_alerta:
        queryset = queryset.filter(estado_alerta=estado_alerta)
    
    serializer = AlertaSerializer(queryset, many=True)
    return Response(serializer.data)



