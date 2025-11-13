"""
Views for Routes app
"""
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import AllowAny
from django.shortcuts import get_object_or_404
from .models import Ruta
from .serializers import RutaListSerializer, RutaDetailSerializer


class RutaViewSet(viewsets.ReadOnlyModelViewSet):
    """ViewSet for public route endpoints"""

    queryset = Ruta.objects.all()
    permission_classes = [AllowAny]

    def get_serializer_class(self):
        if self.action == "list":
            return RutaListSerializer
        return RutaDetailSerializer

    def list(self, request, *args, **kwargs):
        """GET /api/v1/rutas - List all routes"""
        queryset = self.get_queryset()
        lang = request.query_params.get("lang", "es")
        serializer = self.get_serializer(
            queryset, many=True, context={"request": request, "lang": lang}
        )
        return Response(serializer.data)

    def retrieve(self, request, *args, **kwargs):
        """GET /api/v1/rutas/:id - Get route details"""
        instance = self.get_object()
        serializer = self.get_serializer(instance)
        return Response(serializer.data)

