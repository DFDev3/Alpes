from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework_simplejwt.tokens import RefreshToken
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer, TokenRefreshSerializer
from apps.users.serializers import UserSerializer, UserCreateSerializer


class CustomTokenRefreshSerializer(TokenRefreshSerializer):
    """Custom serializer to match API contract format"""

    def validate(self, attrs):
        # Handle both 'refresh_token' and 'refresh' field names
        if "refresh_token" in attrs:
            attrs["refresh"] = attrs.pop("refresh_token")
        data = super().validate(attrs)
        # Rename to match contract
        data["token"] = data["access"]
        data["refresh_token"] = data["refresh"]
        del data["access"]
        del data["refresh"]
        return data


class CustomTokenRefreshView(TokenRefreshView):
    """Custom refresh view to match API contract"""

    serializer_class = CustomTokenRefreshSerializer


class CustomTokenObtainPairSerializer(TokenObtainPairSerializer):
    """Custom serializer to add user data to token response"""

    def validate(self, attrs):
        data = super().validate(attrs)
        user = self.user
        data["user_id"] = str(user.id)
        data["nombre"] = user.get_full_name()
        data["email"] = user.email
        data["role"] = user.role
        data["token"] = data["access"]
        data["refresh_token"] = data["refresh"]
        # Remove access/refresh keys to match contract
        del data["access"]
        del data["refresh"]
        return data


class CustomTokenObtainPairView(TokenObtainPairView):
    """Custom JWT token obtain view"""

    serializer_class = CustomTokenObtainPairSerializer


@api_view(["POST"])
@permission_classes([AllowAny])
def register(request):
    """Register a new user"""
    serializer = UserCreateSerializer(data=request.data)
    if serializer.is_valid():
        user = serializer.save()

        # Generate tokens
        refresh = RefreshToken.for_user(user)

        return Response(
            {
                "turista_id": str(user.id),
                "nombre": user.get_full_name(),
                "email": user.email,
                "token": str(refresh.access_token),
            },
            status=status.HTTP_201_CREATED,
        )

    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


@api_view(["POST"])
def logout(request):
    """Logout user by blacklisting refresh token"""
    try:
        refresh_token = request.data.get("refresh")
        token = RefreshToken(refresh_token)
        token.blacklist()
        return Response(
            {"detail": "Successfully logged out."}, status=status.HTTP_200_OK
        )
    except Exception as e:
        return Response({"detail": str(e)}, status=status.HTTP_400_BAD_REQUEST)
