"""
Tests for user endpoints
"""
import pytest
from rest_framework import status


@pytest.mark.django_db
class TestUserViewSet:
    """Tests for UserViewSet endpoints"""

    def test_get_current_user(self, authenticated_turista_client, turista_user):
        """Test GET /api/v1/users/me"""
        response = authenticated_turista_client.get("/api/v1/users/me/")
        assert response.status_code == status.HTTP_200_OK
        assert response.data["email"] == turista_user.email

    def test_get_current_user_unauthenticated(self, api_client):
        """Test GET /api/v1/users/me without authentication"""
        response = api_client.get("/api/v1/users/me/")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_update_profile(self, authenticated_turista_client, turista_user):
        """Test PUT /api/v1/users/update_profile"""
        data = {
            "first_name": "Updated",
            "last_name": "Name",
            "phone": "1234567890",
        }
        response = authenticated_turista_client.patch(
            "/api/v1/users/update_profile/", data, format="json"
        )
        assert response.status_code == status.HTTP_200_OK
        turista_user.refresh_from_db()
        assert turista_user.first_name == "Updated"
        assert turista_user.last_name == "Name"

