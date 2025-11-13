"""
Admin views for Admin app
"""
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from django.shortcuts import get_object_or_404
from django.db.models import Q
from .models import AdminRutaPermiso
from apps.users.models import User
from apps.alerts.models import Alerta
from apps.experiences.models import Experiencia
from apps.alerts.serializers import AlertaAdminSerializer
from apps.experiences.serializers import ExperienciaAdminSerializer
from common.permissions import IsSuperAdmin, IsAdmin
from rest_framework.pagination import PageNumberPagination


class StandardResultsSetPagination(PageNumberPagination):
    page_size = 50
    page_size_query_param = "limit"
    max_page_size = 100


class AdminUsuarioViewSet(viewsets.ViewSet):
    """Admin ViewSet for user management (SUPER_ADMIN only)"""

    permission_classes = [IsAuthenticated, IsSuperAdmin]

    def list(self, request):
        """GET /api/v1/admin/usuarios - List admin users"""
        admins = User.objects.filter(
            role__in=[User.Role.SUPER_ADMIN, User.Role.ADMIN_LOCAL]
        )

        paginator = StandardResultsSetPagination()
        page = paginator.paginate_queryset(admins, request)
        serializer = self._get_user_serializer(page, many=True)
        return paginator.get_paginated_response(serializer.data)

    def create(self, request):
        """POST /api/v1/admin/usuarios - Create ADMIN_LOCAL user"""
        from apps.users.serializers import UserCreateSerializer

        data = request.data.copy()
        data["role"] = User.Role.ADMIN_LOCAL
        serializer = UserCreateSerializer(data=data)
        if serializer.is_valid():
            user = serializer.save()
            user.role = User.Role.ADMIN_LOCAL
            user.is_staff = True
            user.save()
            return Response(self._get_user_serializer(user).data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @action(detail=True, methods=["post"])
    def permisos(self, request, pk=None):
        """POST /api/v1/admin/usuarios/:id/permisos - Assign route permission"""
        admin = get_object_or_404(User, id=pk)
        ruta_id = request.data.get("ruta_id")
        if not ruta_id:
            return Response(
                {"error": "ruta_id is required"}, status=status.HTTP_400_BAD_REQUEST
            )

        from apps.routes.models import Ruta

        ruta = get_object_or_404(Ruta, id=ruta_id)
        permiso, created = AdminRutaPermiso.objects.get_or_create(
            admin=admin, ruta=ruta
        )
        serializer = self._get_permiso_serializer(permiso)
        return Response(serializer.data, status=status.HTTP_201_CREATED)

    @action(detail=True, methods=["delete"], url_path="permisos/(?P<ruta_id>[^/.]+)")
    def remove_permiso(self, request, pk=None, ruta_id=None):
        """DELETE /api/v1/admin/usuarios/:id/permisos/:ruta_id - Remove permission"""
        admin = get_object_or_404(User, id=pk)
        permiso = get_object_or_404(AdminRutaPermiso, admin=admin, ruta_id=ruta_id)
        permiso.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)

    def _get_user_serializer(self, user_or_users, many=False):
        """Helper to serialize user with permissions"""
        from apps.users.serializers import UserSerializer

        if many:
            users = user_or_users
            data = UserSerializer(users, many=True).data
            for i, user in enumerate(users):
                rutas_asignadas = list(
                    AdminRutaPermiso.objects.filter(admin=user).values_list(
                        "ruta_id", flat=True
                    )
                )
                data[i]["rutas_asignadas"] = [str(r_id) for r_id in rutas_asignadas]
            return data
        else:
            user = user_or_users
            data = UserSerializer(user).data
            rutas_asignadas = list(
                AdminRutaPermiso.objects.filter(admin=user).values_list(
                    "ruta_id", flat=True
                )
            )
            data["rutas_asignadas"] = [str(r_id) for r_id in rutas_asignadas]
            return data

    def _get_permiso_serializer(self, permiso):
        """Helper to serialize permission"""
        return {
            "permiso_id": str(permiso.id),
            "admin_id": str(permiso.admin.id),
            "ruta_id": str(permiso.ruta.id),
        }


class AdminAlertaViewSet(viewsets.ViewSet):
    """Admin ViewSet for alert management"""

    permission_classes = [IsAuthenticated, IsAdmin]
    pagination_class = StandardResultsSetPagination

    def list(self, request):
        """GET /api/v1/admin/alertas - List alerts with filtering"""
        queryset = Alerta.objects.all()

        # Filter by role: SUPER_ADMIN sees all, ADMIN_LOCAL sees only assigned routes
        if request.user.role == User.Role.ADMIN_LOCAL:
            rutas_permitidas = AdminRutaPermiso.objects.filter(
                admin=request.user
            ).values_list("ruta_id", flat=True)
            queryset = queryset.filter(ruta_id__in=rutas_permitidas)

        # Apply filters
        estado = request.query_params.get("estado")
        if estado:
            queryset = queryset.filter(estado_alerta=estado)

        ruta_id = request.query_params.get("ruta_id")
        if ruta_id:
            queryset = queryset.filter(ruta_id=ruta_id)

        # Paginate
        paginator = self.pagination_class()
        page = paginator.paginate_queryset(queryset, request)
        serializer = AlertaAdminSerializer(page, many=True)
        return paginator.get_paginated_response(serializer.data)

    def update(self, request, pk=None):
        """PUT /api/v1/admin/alertas/:id - Update alert status"""
        alerta = get_object_or_404(Alerta, id=pk)

        # Check permissions for ADMIN_LOCAL
        if request.user.role == User.Role.ADMIN_LOCAL:
            if not AdminRutaPermiso.objects.filter(
                admin=request.user, ruta=alerta.ruta
            ).exists():
                return Response(
                    {"error": "Permission denied"}, status=status.HTTP_403_FORBIDDEN
                )

        estado_alerta = request.data.get("estado_alerta")
        if estado_alerta:
            alerta.estado_alerta = estado_alerta
            alerta.save()

        serializer = AlertaAdminSerializer(alerta)
        return Response(serializer.data)


class AdminExperienciaViewSet(viewsets.ViewSet):
    """Admin ViewSet for experience management"""

    permission_classes = [IsAuthenticated, IsAdmin]
    pagination_class = StandardResultsSetPagination

    def list(self, request):
        """GET /api/v1/admin/experiencias - List experiences with filtering"""
        queryset = Experiencia.objects.all()

        # Filter by role: SUPER_ADMIN sees all, ADMIN_LOCAL sees only assigned routes
        if request.user.role == User.Role.ADMIN_LOCAL:
            rutas_permitidas = AdminRutaPermiso.objects.filter(
                admin=request.user
            ).values_list("ruta_id", flat=True)
            queryset = queryset.filter(ruta_id__in=rutas_permitidas)

        # Apply filters
        ruta_id = request.query_params.get("ruta_id")
        if ruta_id:
            queryset = queryset.filter(ruta_id=ruta_id)

        # Paginate
        paginator = self.pagination_class()
        page = paginator.paginate_queryset(queryset, request)
        serializer = ExperienciaAdminSerializer(page, many=True)
        return paginator.get_paginated_response(serializer.data)

    def destroy(self, request, pk=None):
        """DELETE /api/v1/admin/experiencias/:id - Delete experience"""
        experiencia = get_object_or_404(Experiencia, id=pk)

        # Check permissions for ADMIN_LOCAL
        if request.user.role == User.Role.ADMIN_LOCAL:
            if not AdminRutaPermiso.objects.filter(
                admin=request.user, ruta=experiencia.ruta
            ).exists():
                return Response(
                    {"error": "Permission denied"}, status=status.HTTP_403_FORBIDDEN
                )

        experiencia.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


class AdminDashboardViewSet(viewsets.ViewSet):
    """Admin ViewSet for dashboard statistics"""

    permission_classes = [IsAuthenticated, IsAdmin]

    def list(self, request):
        """GET /api/v1/admin/dashboard - Get dashboard statistics"""
        from apps.admin_management.models import AdminRutaPermiso
        from django.db.models import Count, Avg, Q

        # Base querysets
        alertas_queryset = Alerta.objects.all()
        experiencias_queryset = Experiencia.objects.all()

        # Filter by role
        if request.user.role == User.Role.ADMIN_LOCAL:
            rutas_permitidas = AdminRutaPermiso.objects.filter(
                admin=request.user
            ).values_list("ruta_id", flat=True)
            alertas_queryset = alertas_queryset.filter(ruta_id__in=rutas_permitidas)
            experiencias_queryset = experiencias_queryset.filter(
                ruta_id__in=rutas_permitidas
            )

        # Calculate statistics
        total_turistas = User.objects.filter(role=User.Role.TURISTA).count()
        total_alertas_nuevas = alertas_queryset.filter(
            estado_alerta="NUEVA"
        ).count()
        calificacion_promedio = experiencias_queryset.aggregate(
            avg=Avg("calificacion")
        )["avg"] or 0

        # Alertas por tipo
        alertas_por_tipo = (
            alertas_queryset.values("tipo_alerta")
            .annotate(cantidad=Count("id"))
            .values("tipo", "cantidad")
        )
        alertas_por_tipo = [
            {"tipo": item["tipo_alerta"], "cantidad": item["cantidad"]}
            for item in alertas_por_tipo
        ]

        # Rutas más visitadas (by experiences count)
        rutas_mas_visitadas = (
            experiencias_queryset.values("ruta__nombre")
            .annotate(cantidad=Count("id"))
            .order_by("-cantidad")[:5]
        )

        return Response(
            {
                "total_turistas": total_turistas,
                "total_alertas_nuevas": total_alertas_nuevas,
                "calificacion_promedio": round(calificacion_promedio, 2),
                "alertas_por_tipo": alertas_por_tipo,
                "rutas_mas_visitadas": list(rutas_mas_visitadas),
            }
        )


class AdminReportesViewSet(viewsets.ViewSet):
    """Admin ViewSet for reports generation"""

    permission_classes = [IsAuthenticated, IsAdmin]

    def list(self, request):
        """GET /api/v1/admin/reportes - Generate reports"""
        from apps.admin_management.models import AdminRutaPermiso
        from django.http import HttpResponse
        from datetime import datetime
        import json

        formato = request.query_params.get("formato", "json")
        tipo = request.query_params.get("tipo", "alertas")
        fecha_inicio = request.query_params.get("fecha_inicio")
        fecha_fin = request.query_params.get("fecha_fin")

        # Base querysets
        if tipo == "alertas":
            queryset = Alerta.objects.all()
        elif tipo == "experiencias":
            queryset = Experiencia.objects.all()
        else:
            return Response(
                {"error": "Invalid tipo. Use 'alertas' or 'experiencias'"},
                status=status.HTTP_400_BAD_REQUEST,
            )

        # Filter by role
        if request.user.role == User.Role.ADMIN_LOCAL:
            rutas_permitidas = AdminRutaPermiso.objects.filter(
                admin=request.user
            ).values_list("ruta_id", flat=True)
            queryset = queryset.filter(ruta_id__in=rutas_permitidas)

        # Apply date filters
        if fecha_inicio:
            queryset = queryset.filter(created_at__gte=fecha_inicio)
        if fecha_fin:
            queryset = queryset.filter(created_at__lte=fecha_fin)

        # For now, return JSON. In production, generate PDF/Excel files
        if formato == "json":
            if tipo == "alertas":
                serializer = AlertaAdminSerializer(queryset, many=True)
            else:
                serializer = ExperienciaAdminSerializer(queryset, many=True)
            return Response(serializer.data)
        else:
            # Placeholder for PDF/Excel generation
            return Response(
                {"message": f"{formato.upper()} generation not yet implemented"},
                status=status.HTTP_501_NOT_IMPLEMENTED,
            )

