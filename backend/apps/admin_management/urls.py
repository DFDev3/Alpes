"""
URLs for Admin app
"""
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    AdminUsuarioViewSet,
    AdminAlertaViewSet,
    AdminExperienciaViewSet,
    AdminDashboardViewSet,
    AdminReportesViewSet,
)
from apps.routes.admin_views import AdminRutaViewSet
from apps.services.admin_views import AdminServicioViewSet

router = DefaultRouter()
router.register(r"usuarios", AdminUsuarioViewSet, basename="admin-usuario")
router.register(r"alertas", AdminAlertaViewSet, basename="admin-alerta")
router.register(r"experiencias", AdminExperienciaViewSet, basename="admin-experiencia")
router.register(r"rutas", AdminRutaViewSet, basename="admin-ruta")
router.register(r"servicios", AdminServicioViewSet, basename="admin-servicio")
router.register(r"dashboard", AdminDashboardViewSet, basename="admin-dashboard")
router.register(r"reportes", AdminReportesViewSet, basename="admin-reportes")

urlpatterns = [
    path("", include(router.urls)),
]

