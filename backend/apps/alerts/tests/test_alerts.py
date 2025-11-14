import json

import pytest
from rest_framework import status

from apps.alerts.models import Alerta
from apps.users.models import User


@pytest.mark.django_db
class TestAlertEndpoints:
    def test_create_alert_success(self, authenticated_turista_client, ruta_factory):
        ruta = ruta_factory()
        payload = {
            "ruta_id": str(ruta.id),
            "tipo_alerta": "OBSTACULO",
            "descripcion_texto": "Camino bloqueado",
            "latitud": 1.1,
            "longitud": -72.5,
            "fecha_creacion_local": "2025-11-01T10:00:00-05:00",
        }
        response = authenticated_turista_client.post(
            "/api/v1/alertas/", {"data": json.dumps(payload)}, format="multipart"
        )
        assert response.status_code == status.HTTP_201_CREATED
        assert response.data["estado_alerta"] == "NUEVA"

    def test_delete_alert_owner(self, authenticated_turista_client, alerta_factory):
        alerta = alerta_factory()
        response = authenticated_turista_client.delete(f"/api/v1/alertas/{alerta.id}/")
        assert response.status_code == status.HTTP_204_NO_CONTENT

    def test_delete_alert_forbidden(self, authenticated_turista_client, ruta_factory):
        other_turista = User.objects.create_user(
            email="otra.turista@example.com",
            password="Secreto123!",
            role=User.Role.TURISTA,
        )
        alerta = Alerta.objects.create(
            turista=other_turista,
            ruta=ruta_factory(),
            tipo_alerta="QUEJA",
            descripcion_texto="Prueba",
            latitud=0.0,
            longitud=0.0,
            fecha_creacion_local="2025-11-01T10:00:00-05:00",
        )
        response = authenticated_turista_client.delete(f"/api/v1/alertas/{alerta.id}/")
        assert response.status_code == status.HTTP_403_FORBIDDEN

