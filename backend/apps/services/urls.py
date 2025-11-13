"""
URLs for Services app
"""
from django.urls import path
from .views import buscar_servicios

urlpatterns = [
    path("servicios/buscar/", buscar_servicios, name="buscar_servicios"),
]

