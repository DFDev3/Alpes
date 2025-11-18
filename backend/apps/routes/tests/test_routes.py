import pytest
from rest_framework import status

from apps.routes.models import Ruta


@pytest.fixture
def ruta_factory(db):
    def _create(**kwargs):
        defaults = {
            "nombre_i18n": {"es": "Nombre", "en": "Name", "fr": "Nom"},
            "descripcion_i18n": {"es": "Desc", "en": "Desc", "fr": "Desc"},
            "distancia_km": 5.0,
            "duracion_horas": 1.5,
            "dificultad": "FACIL",
            "geofence_polygon": {},
        }
        defaults.update(kwargs)
        return Ruta.objects.create(**defaults)
    return _create


@pytest.mark.django_db
class TestRoutesEndpoints:
    def test_list_routes_public(self, api_client, ruta_factory):
        ruta = ruta_factory(nombre_i18n={"es": "Ruta prueba", "en": "Test Route", "fr": "Route test"})
        response = api_client.get("/api/v1/rutas/")
        assert response.status_code == status.HTTP_200_OK
        assert response.data
        assert any(item["ruta_id"] == str(ruta.id) for item in response.data)
        # Verify i18n format
        route_data = next(item for item in response.data if item["ruta_id"] == str(ruta.id))
        assert isinstance(route_data["nombre_i18n"], dict)
        assert "es" in route_data["nombre_i18n"]
        assert "en" in route_data["nombre_i18n"]
        assert "fr" in route_data["nombre_i18n"]

    def test_route_detail(self, api_client, ruta_factory):
        ruta = ruta_factory(
            nombre_i18n={"es": "Ruta prueba"}, descripcion_i18n={"es": "Desc"}
        )
        response = api_client.get(f"/api/v1/rutas/{ruta.id}/")
        assert response.status_code == status.HTTP_200_OK
        assert response.data["nombre_i18n"]["es"] == "Ruta prueba"

