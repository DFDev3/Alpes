"""
Tests for authentication endpoints
"""
import pytest
from django.contrib.auth import get_user_model
from rest_framework import status

User = get_user_model()


@pytest.mark.django_db
class TestRegister:
    """Tests for POST /api/v1/auth/register"""

    def test_register_success(self, api_client):
        """Test successful user registration"""
        data = {
            "nombre": "Juan Turista",
            "email": "juan@turista.com",
            "password": "password_seguro_123",
            "password_confirm": "password_seguro_123",
            "consentimiento_informado": True,
        }
        response = api_client.post("/api/v1/auth/register/", data, format="json")
        assert response.status_code == status.HTTP_201_CREATED
        assert "turista_id" in response.data
        assert "nombre" in response.data
        assert response.data["nombre"] == "Juan Turista"
        assert response.data["email"] == "juan@turista.com"
        assert "token" in response.data
        assert User.objects.filter(email="juan@turista.com").exists()

    def test_register_password_mismatch(self, api_client):
        """Test registration with mismatched passwords"""
        data = {
            "nombre": "Juan Turista",
            "email": "juan@turista.com",
            "password": "password_seguro_123",
            "password_confirm": "different_password",
            "consentimiento_informado": True,
        }
        response = api_client.post("/api/v1/auth/register/", data, format="json")
        assert response.status_code == status.HTTP_400_BAD_REQUEST

    def test_register_duplicate_email(self, api_client, turista_user):
        """Test registration with duplicate email"""
        data = {
            "nombre": "Another User",
            "email": turista_user.email,
            "password": "password_seguro_123",
            "password_confirm": "password_seguro_123",
            "consentimiento_informado": True,
        }
        response = api_client.post("/api/v1/auth/register/", data, format="json")
        assert response.status_code == status.HTTP_400_BAD_REQUEST

    def test_register_missing_consentimiento(self, api_client):
        """Test registration without consentimiento_informado"""
        data = {
            "nombre": "Juan Turista",
            "email": "juan@turista.com",
            "password": "password_seguro_123",
            "password_confirm": "password_seguro_123",
        }
        response = api_client.post("/api/v1/auth/register/", data, format="json")
        assert response.status_code == status.HTTP_400_BAD_REQUEST


@pytest.mark.django_db
class TestLogin:
    """Tests for POST /api/v1/auth/login"""

    def test_login_success(self, api_client, turista_user):
        """Test successful login"""
        data = {
            "email": turista_user.email,
            "password": "testpass123",
        }
        response = api_client.post("/api/v1/auth/login/", data, format="json")
        assert response.status_code == status.HTTP_200_OK
        assert "user_id" in response.data
        assert "nombre" in response.data
        assert "email" in response.data
        assert "role" in response.data
        assert response.data["role"] == "TURISTA"
        assert "token" in response.data
        assert "refresh_token" in response.data

    def test_login_wrong_password(self, api_client, turista_user):
        """Test login with wrong password"""
        data = {
            "email": turista_user.email,
            "password": "wrong_password",
        }
        response = api_client.post("/api/v1/auth/login/", data, format="json")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_login_nonexistent_user(self, api_client):
        """Test login with non-existent user"""
        data = {
            "email": "nonexistent@test.com",
            "password": "password123",
        }
        response = api_client.post("/api/v1/auth/login/", data, format="json")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_login_admin_user(self, api_client, super_admin_user):
        """Test login with admin user"""
        data = {
            "email": super_admin_user.email,
            "password": "testpass123",
        }
        response = api_client.post("/api/v1/auth/login/", data, format="json")
        assert response.status_code == status.HTTP_200_OK
        assert response.data["role"] == "SUPER_ADMIN"


@pytest.mark.django_db
class TestRefresh:
    """Tests for POST /api/v1/auth/refresh"""

    def test_refresh_success(self, api_client, turista_user):
        """Test successful token refresh"""
        from rest_framework_simplejwt.tokens import RefreshToken

        refresh = RefreshToken.for_user(turista_user)
        data = {"refresh": str(refresh)}
        response = api_client.post("/api/v1/auth/refresh/", data, format="json")
        assert response.status_code == status.HTTP_200_OK
        assert "token" in response.data
        assert "refresh_token" in response.data

    def test_refresh_invalid_token(self, api_client):
        """Test refresh with invalid token"""
        data = {"refresh": "invalid_token"}
        response = api_client.post("/api/v1/auth/refresh/", data, format="json")
        assert response.status_code == status.HTTP_401_UNAUTHORIZED


@pytest.mark.django_db
class TestLogout:
    """Tests for POST /api/v1/auth/logout"""

    def test_logout_success(self, authenticated_turista_client, turista_user):
        """Test successful logout"""
        from rest_framework_simplejwt.tokens import RefreshToken

        refresh = RefreshToken.for_user(turista_user)
        data = {"refresh": str(refresh)}
        response = authenticated_turista_client.post("/api/v1/auth/logout/", data, format="json")
        assert response.status_code == status.HTTP_200_OK

