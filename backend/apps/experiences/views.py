"""
Views for Experiences app
"""
import json
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated, AllowAny
from rest_framework.response import Response
from django.shortcuts import get_object_or_404
from drf_spectacular.utils import extend_schema, OpenApiResponse
from .models import Experiencia, ImagenExperiencia
from .serializers import (
    ExperienciaSerializer,
    ExperienciaCreateSerializer,
    ExperienciaUpdateSerializer,
)
from apps.users.models import User
from common.permissions import IsOwner


@extend_schema(
    tags=["Experiences"],
    summary="Create Experience",
    description="Create a new experience with optional images.",
    request=ExperienciaCreateSerializer,
    responses={
        201: OpenApiResponse(
            description="Experience created successfully",
            response=ExperienciaSerializer,
        ),
        400: OpenApiResponse(description="Invalid input data"),
        403: OpenApiResponse(description="Only tourists can create experiences"),
        401: OpenApiResponse(description="User not authenticated"),
    },
)
@api_view(["GET", "POST"])
@permission_classes([AllowAny])
def crear_experiencia(request):
    """GET/POST /api/v1/experiencias - List experiences or create a new one"""
    if request.method == "GET":
        return listar_experiencias(request)
    
    # POST - Create experience with optional images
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


@extend_schema(
    tags=["Experiences"],
    summary="List Experiences",
    description="Retrieve a list of experiences. Can be filtered by route.",
    parameters=[
        {
            "name": "ruta_id",
            "in": "query",
            "description": "Filter experiences by route ID",
            "schema": {"type": "string", "format": "uuid"},
        },
    ],
    responses={
        200: OpenApiResponse(
            description="Experiences retrieved successfully",
            response=ExperienciaSerializer(many=True),
        ),
    },
)
def listar_experiencias(request):
    """GET /api/v1/experiencias - List all experiences
    
    Returns a list of experiences with optional filtering by route.
    
    **Query Parameters:**
    - `ruta_id`: Filter experiences by route UUID (optional)
    
    **Authentication:** Not required (public endpoint)
    """
    queryset = Experiencia.objects.all()
    
    ruta_id = request.query_params.get("ruta_id")
    if ruta_id:
        queryset = queryset.filter(ruta_id=ruta_id)
    
    serializer = ExperienciaSerializer(queryset, many=True)
    return Response(serializer.data)


@extend_schema(
    tags=["Experiences"],
    summary="Get, Update, or Delete Experience",
    description="Retrieve, update, or delete a specific experience.",
    request=ExperienciaUpdateSerializer,
    responses={
        200: OpenApiResponse(
            description="Experience retrieved/updated successfully",
            response=ExperienciaSerializer,
        ),
        204: OpenApiResponse(description="Experience deleted successfully"),
        404: OpenApiResponse(description="Experience not found"),
        403: OpenApiResponse(description="Permission denied"),
        401: OpenApiResponse(description="User not authenticated"),
    },
)
@api_view(["GET", "PUT", "PATCH", "DELETE"])
@permission_classes([AllowAny])
def obtener_experiencia(request, id):
    """GET/PUT/PATCH/DELETE /api/v1/experiencias/:id - Get, update, or delete experience"""
    experiencia = get_object_or_404(Experiencia, id=id)
    
    if request.method == "GET":
        serializer = ExperienciaSerializer(experiencia)
        return Response(serializer.data)
    
    elif request.method in ["PUT", "PATCH"]:
        # Check authentication
        if not request.user.is_authenticated:
            return Response(
                {"error": "Authentication required"},
                status=status.HTTP_401_UNAUTHORIZED,
            )
        # Check permissions: only owner can update
        if experiencia.turista != request.user:
            return Response(
                {"error": "Permission denied. You can only update your own experiences."},
                status=status.HTTP_403_FORBIDDEN,
            )
        
        partial = request.method == "PATCH"
        serializer = ExperienciaUpdateSerializer(
            experiencia, data=request.data, partial=partial
        )
        if serializer.is_valid():
            serializer.save()
            response_serializer = ExperienciaSerializer(experiencia)
            return Response(response_serializer.data)
        
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)
    
    elif request.method == "DELETE":
        # Check authentication
        if not request.user.is_authenticated:
            return Response(
                {"error": "Authentication required"},
                status=status.HTTP_401_UNAUTHORIZED,
            )
        # Check permissions: only owner can delete
        if experiencia.turista != request.user:
            return Response(
                {"error": "Permission denied. You can only delete your own experiences."},
                status=status.HTTP_403_FORBIDDEN,
            )
        
        experiencia.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)

