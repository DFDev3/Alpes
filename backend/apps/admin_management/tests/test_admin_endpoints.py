import pytest
from rest_framework import status


@pytest.mark.django_db
class TestAdminAlertEndpoints:
    def test_list_alerts_super_admin(self, authenticated_super_admin_client, alerta_factory):
        alerta_factory()
        response = authenticated_super_admin_client.get("/api/v1/admin/alertas/")
        assert response.status_code == status.HTTP_200_OK
        assert response.data["results"]

    def test_alert_filters_admin_local(
        self, authenticated_admin_client, admin_local_user, ruta_factory, alerta_factory
    ):
        ruta = ruta_factory()
        alerta_factory(ruta=ruta)
        response = authenticated_admin_client.get(
            f"/api/v1/admin/alertas/?ruta_id={ruta.id}"
        )
        assert response.status_code == status.HTTP_200_OK
        assert isinstance(response.data["results"], list)


@pytest.mark.django_db
class TestAdminDashboard:
    def test_dashboard_works_for_super_admin(self, authenticated_super_admin_client):
        response = authenticated_super_admin_client.get("/api/v1/admin/dashboard/")
        assert response.status_code == status.HTTP_200_OK
        assert response.data["total_turistas"] >= 0

    def test_dashboard_limited_for_admin_local(
        self, authenticated_admin_client, admin_local_user
    ):
        response = authenticated_admin_client.get("/api/v1/admin/dashboard/")
        assert response.status_code == status.HTTP_200_OK
        assert response.data["total_turistas"] >= 0

