import pytest  # type: ignore[import]
from rest_framework import status  # type: ignore[import]


@pytest.fixture
def servicio_factory(db, ruta_factory):
    def _create(**kwargs):
        defaults = {
            "ruta": ruta_factory(),
            "nombre_i18n": {"es": "Servicio", "en": "Service", "fr": "Service"},
            "tipo_servicio": "POLICIA",
            "telefono": "123",
            "enlace_web": "https://example.com",
            "latitud": 1.1,
            "longitud": -72.1,
        }
        defaults.update(kwargs)
        from apps.services.models import Servicio

        return Servicio.objects.create(**defaults)

    return _create


@pytest.mark.django_db
class TestServiceSearch:
    def test_search_by_type(self, api_client, servicio_factory):
        servicio_factory(tipo_servicio="POLICIA")
        servicio_factory(tipo_servicio="HOSPITAL")
        response = api_client.get("/api/v1/servicios/buscar/?tipo=POLICIA")
        assert response.status_code == status.HTTP_200_OK
        assert all(item["tipo_servicio"] == "POLICIA" for item in response.data)

    def test_search_by_proximity(self, api_client, servicio_factory):
        servicio_factory(latitud=1.0, longitud=-72.0)
        response = api_client.get(
            "/api/v1/servicios/buscar/?cerca_de_lat=1.0&cerca_de_lng=-72.0&radio_km=10"
        )
        assert response.status_code == status.HTTP_200_OK
        assert response.data

    def test_invalid_coordinates(self, api_client):
        response = api_client.get("/api/v1/servicios/buscar/?cerca_de_lat=abc&cerca_de_lng=xyz")
        assert response.status_code == status.HTTP_400_BAD_REQUEST

