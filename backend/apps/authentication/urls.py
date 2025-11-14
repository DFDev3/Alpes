from django.urls import path
from .views import CustomTokenObtainPairView, CustomTokenRefreshView, register, logout

urlpatterns = [
    # JWT Authentication
    path("login/", CustomTokenObtainPairView.as_view(), name="token_obtain_pair"),
    path("refresh/", CustomTokenRefreshView.as_view(), name="token_refresh"),
    path("register/", register, name="register"),
    path("logout/", logout, name="logout"),
]
