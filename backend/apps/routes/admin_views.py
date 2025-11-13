"""
Admin views for Routes app
"""
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from django.shortcuts import get_object_or_404
from .models import Ruta
from .serializers import RutaDetailSerializer
from common.permissions import IsSuperAdmin, IsAdminLocalOrSuperAdmin
from apps.admin_management.models import AdminRutaPermiso


class AdminRutaViewSet(viewsets.ModelViewSet):
    """Admin ViewSet for route management"""

    queryset = Ruta.objects.all()
    serializer_class = RutaDetailSerializer
    permission_classes = [IsAuthenticated, IsAdminLocalOrSuperAdmin]

    def get_permissions(self):
        """Override permissions based on action"""
        if self.action == "create" or self.action == "destroy":
            return [IsAuthenticated(), IsSuperAdmin()]
        return [IsAuthenticated(), IsAdminLocalOrSuperAdmin()]

    def create(self, request, *args, **kwargs):
        """POST /api/v1/admin/rutas - Create route (SUPER_ADMIN only)"""
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        self.perform_create(serializer)
        return Response(serializer.data, status=status.HTTP_201_CREATED)

    def update(self, request, *args, **kwargs):
        """PUT /api/v1/admin/rutas/:id - Update route"""
        partial = kwargs.pop("partial", False)
        instance = self.get_object()
        serializer = self.get_serializer(instance, data=request.data, partial=partial)
        serializer.is_valid(raise_exception=True)
        self.perform_update(serializer)
        return Response(serializer.data)

    def destroy(self, request, *args, **kwargs):
        """DELETE /api/v1/admin/rutas/:id - Delete route (SUPER_ADMIN only)"""
        instance = self.get_object()
        self.perform_destroy(instance)
        return Response(status=status.HTTP_204_NO_CONTENT)

    @action(detail=True, methods=["post"])
    def servicios(self, request, pk=None):
        """POST /api/v1/admin/rutas/:id/servicios - Add service to route"""
        ruta = self.get_object()
        from apps.services.models import Servicio
        from apps.services.serializers import ServicioSerializer

        serializer = ServicioSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save(ruta=ruta)
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @action(detail=True, methods=["post"])
    def conectividad(self, request, pk=None):
        """POST /api/v1/admin/rutas/:id/conectividad - Add connectivity data"""
        ruta = self.get_object()
        from apps.connectivity.models import DatoConectividadOficial
        from apps.connectivity.serializers import DatoConectividadOficialSerializer

        serializer = DatoConectividadOficialSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save(ruta=ruta)
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

