"""
URLs for Services app
"""
from django.urls import path
from .views import buscar_servicios, listar_servicios, obtener_servicio

urlpatterns = [
    path("servicios/", listar_servicios, name="listar_servicios"),
    path("servicios/<uuid:id>/", obtener_servicio, name="obtener_servicio"),
    path("servicios/buscar/", buscar_servicios, name="buscar_servicios"),
]

