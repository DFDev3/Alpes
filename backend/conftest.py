"""
Pytest configuration and fixtures for the Alpes backend
"""
import pytest
from django.contrib.auth import get_user_model
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import RefreshToken

User = get_user_model()


@pytest.fixture
def api_client():
    """API client fixture"""
    return APIClient()


@pytest.fixture
def turista_user(db):
    """Create a turista user"""
    return User.objects.create_user(
        email="turista@test.com",
        password="testpass123",
        first_name="Juan",
        last_name="Turista",
        role=User.Role.TURISTA,
        consentimiento_informado=True,
    )


@pytest.fixture
def admin_local_user(db):
    """Create an admin local user"""
    return User.objects.create_user(
        email="admin@test.com",
        password="testpass123",
        first_name="Admin",
        last_name="Local",
        role=User.Role.ADMIN_LOCAL,
        is_staff=True,
    )


@pytest.fixture
def super_admin_user(db):
    """Create a super admin user"""
    return User.objects.create_superuser(
        email="superadmin@test.com",
        password="testpass123",
        first_name="Super",
        last_name="Admin",
    )


@pytest.fixture
def authenticated_turista_client(api_client, turista_user):
    """API client authenticated as turista"""
    refresh = RefreshToken.for_user(turista_user)
    api_client.credentials(HTTP_AUTHORIZATION=f"Bearer {refresh.access_token}")
    return api_client


@pytest.fixture
def authenticated_admin_client(api_client, admin_local_user):
    """API client authenticated as admin local"""
    refresh = RefreshToken.for_user(admin_local_user)
    api_client.credentials(HTTP_AUTHORIZATION=f"Bearer {refresh.access_token}")
    return api_client


@pytest.fixture
def authenticated_super_admin_client(api_client, super_admin_user):
    """API client authenticated as super admin"""
    refresh = RefreshToken.for_user(super_admin_user)
    api_client.credentials(HTTP_AUTHORIZATION=f"Bearer {refresh.access_token}")
    return api_client

