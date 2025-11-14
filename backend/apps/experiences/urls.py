"""
URLs for Experiences app
"""
from django.urls import path
from .views import crear_experiencia, obtener_experiencia

urlpatterns = [
    path("experiencias/", crear_experiencia, name="experiencias"),
    path("experiencias/<uuid:id>/", obtener_experiencia, name="experiencia_detail"),
]

