"""
URLs for Alerts app
"""
from django.urls import path
from .views import crear_alerta, eliminar_alerta

urlpatterns = [
    path("alertas/", crear_alerta, name="alertas"),
    path("alertas/<uuid:id>/", eliminar_alerta, name="alerta_detail"),
]

