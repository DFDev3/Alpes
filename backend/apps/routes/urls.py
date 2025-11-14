"""
URLs for Routes app
"""
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import RutaViewSet

router = DefaultRouter()
router.register(r"rutas", RutaViewSet, basename="ruta")

urlpatterns = [
    path("", include(router.urls)),
]

