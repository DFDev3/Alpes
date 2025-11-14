import pytest
from rest_framework import status


@pytest.mark.django_db
class TestExperiencesEndpoints:
    def test_create_experience_success(self, authenticated_turista_client, ruta_factory):
        ruta = ruta_factory()
        payload = {
            "ruta_id": str(ruta.id),
            "texto_experiencia": "Excelente sendero",
            "calificacion": 5,
            "latitud": 1.2,
            "longitud": -72.1,
            "fecha_creacion_local": "2025-11-01T12:00:00-05:00",
        }
        response = authenticated_turista_client.post(
            "/api/v1/experiencias/", payload, format="json"
        )
        assert response.status_code == status.HTTP_201_CREATED
        assert response.data["calificacion"] == 5
        assert "experiencia_id" in response.data

    def test_create_experience_requires_auth(self, api_client, ruta_factory):
        ruta = ruta_factory()
        payload = {
            "ruta_id": str(ruta.id),
            "texto_experiencia": "Sin login",
            "calificacion": 4,
            "latitud": 1.3,
            "longitud": -72.2,
            "fecha_creacion_local": "2025-11-01T12:00:00-05:00",
        }
        response = api_client.post("/api/v1/experiencias/", payload, format="json")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

