"""
URLs for Alerts app
"""
from django.urls import path
from .views import crear_alerta, eliminar_alerta

urlpatterns = [
    path("alertas/", crear_alerta, name="crear_alerta"),
    path("alertas/<uuid:id>/", eliminar_alerta, name="eliminar_alerta"),
]

