"""
URLs for Experiences app
"""
from django.urls import path
from .views import crear_experiencia

urlpatterns = [
    path("experiencias/", crear_experiencia, name="crear_experiencia"),
]

