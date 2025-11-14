from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework_simplejwt.tokens import RefreshToken
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer, TokenRefreshSerializer
from drf_spectacular.utils import extend_schema, OpenApiResponse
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


@extend_schema(
    tags=["Authentication"],
    summary="Refresh JWT Token",
    description="Refresh an expired JWT access token using a valid refresh token.",
    request=CustomTokenRefreshSerializer,
    responses={
        200: OpenApiResponse(
            description="Token refreshed successfully",
            examples={
                "application/json": {
                    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
                    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
                }
            },
        ),
        401: OpenApiResponse(description="Invalid or expired refresh token"),
    },
)
class CustomTokenRefreshView(TokenRefreshView):
    """Refresh view to obtain a new access token from a refresh token.
    
    This endpoint allows you to get a new access token without needing to log in again.
    The refresh token remains valid for 7 days.
    """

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


@extend_schema(
    tags=["Authentication"],
    summary="User Login",
    description="Authenticate a user and obtain JWT tokens for API access.",
    request=CustomTokenObtainPairSerializer,
    responses={
        200: OpenApiResponse(
            description="Login successful",
            examples={
                "application/json": {
                    "user_id": "550e8400-e29b-41d4-a716-446655440000",
                    "nombre": "John Doe",
                    "email": "user@example.com",
                    "role": "TURISTA",
                    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
                    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
                }
            },
        ),
        401: OpenApiResponse(description="Invalid email or password"),
    },
)
class CustomTokenObtainPairView(TokenObtainPairView):
    """Login endpoint to obtain JWT tokens.
    
    Returns both an access token (valid for 1 hour) and a refresh token (valid for 7 days).
    Use the access token in the Authorization header for subsequent API requests.
    """

    serializer_class = CustomTokenObtainPairSerializer


@extend_schema(
    tags=["Authentication"],
    summary="User Registration",
    description="Register a new user account. No authentication required.",
    request=UserCreateSerializer,
    responses={
        201: OpenApiResponse(
            description="User registered successfully",
            examples={
                "application/json": {
                    "turista_id": "550e8400-e29b-41d4-a716-446655440000",
                    "nombre": "John Doe",
                    "email": "user@example.com",
                    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
                }
            },
        ),
        400: OpenApiResponse(description="Invalid input or email already exists"),
    },
)
@api_view(["POST"])
@permission_classes([AllowAny])
def register(request):
    """Register a new user account.
    
    **Request body:**
    - `email`: User email (must be unique)
    - `password`: User password (min 8 characters)
    - `password_confirm`: Password confirmation (must match password)
    - `nombre`: Full name (optional)
    - `first_name`: First name (optional)
    - `last_name`: Last name (optional)
    - `phone`: Phone number (optional)
    - `consentimiento_informado`: Informed consent checkbox (required, must be true)
    
    **Response:**
    - `turista_id`: User ID
    - `nombre`: User's full name
    - `email`: User email
    - `token`: JWT access token for immediate login
    """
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


@extend_schema(
    tags=["Authentication"],
    summary="User Logout",
    description="Logout a user by blacklisting their refresh token.",
    request={"type": "object", "properties": {"refresh_token": {"type": "string"}}},
    responses={
        200: OpenApiResponse(
            description="Successfully logged out",
            examples={"application/json": {"detail": "Successfully logged out."}},
        ),
        400: OpenApiResponse(description="Refresh token required or invalid"),
        401: OpenApiResponse(description="User not authenticated"),
    },
)
@api_view(["POST"])
@permission_classes([IsAuthenticated])
def logout(request):
    """Logout the current user.
    
    Invalidates the refresh token so it cannot be used again.
    After logout, the access token will still be valid until it expires.
    
    **Request body:**
    - `refresh_token` or `refresh`: The refresh token to invalidate
    
    **Authentication:** Required (Bearer token)
    """
    try:
        refresh_token = request.data.get("refresh") or request.data.get("refresh_token")
        if not refresh_token:
            return Response({"detail": "Refresh token is required."}, status=status.HTTP_400_BAD_REQUEST)
        token = RefreshToken(refresh_token)
        token.blacklist()
        return Response(
            {"detail": "Successfully logged out."}, status=status.HTTP_200_OK
        )
    except Exception as e:
        return Response({"detail": str(e)}, status=status.HTTP_400_BAD_REQUEST)
