"""
Admin views for Routes app
"""
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from rest_framework.parsers import MultiPartParser, FormParser, JSONParser
from django.shortcuts import get_object_or_404
from django.db.models import Q
from .models import Ruta
from .serializers import RutaDetailSerializer, RutaAdminCreateSerializer
from common.permissions import IsSuperAdmin, IsAdminLocalOrSuperAdmin
from apps.admin_management.models import AdminRutaPermiso, AdminMunicipioPermiso


class AdminRutaViewSet(viewsets.ModelViewSet):
    """Admin ViewSet for route management"""

    permission_classes = [IsAuthenticated, IsAdminLocalOrSuperAdmin]
    parser_classes = [MultiPartParser, FormParser, JSONParser]

    def get_queryset(self):
        """Filter routes based on admin permissions"""
        user = self.request.user
        
        # Super admins see all routes
        if user.role == 'SUPER_ADMIN':
            return Ruta.objects.all()
        
        # Local admins only see routes in their assigned municipalities
        municipios_permitidos = AdminMunicipioPermiso.objects.filter(
            admin=user
        ).values_list('municipio', flat=True)
        
        if municipios_permitidos:
            # Show routes where origin OR destination is in allowed municipalities
            return Ruta.objects.filter(
                Q(municipio_origen__in=municipios_permitidos) |
                Q(municipio_destino__in=municipios_permitidos)
            )
        
        # Fallback to route-specific permissions if no municipality permissions
        rutas_permitidas = AdminRutaPermiso.objects.filter(
            admin=user
        ).values_list('ruta_id', flat=True)
        
        return Ruta.objects.filter(id__in=rutas_permitidas)

    def get_serializer_class(self):
        """Use different serializers for create/update vs read"""
        if self.action in ["create", "update", "partial_update"]:
            return RutaAdminCreateSerializer
        return RutaDetailSerializer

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

