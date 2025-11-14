from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, AllowAny
from drf_spectacular.utils import extend_schema, OpenApiResponse
from .models import User
from .serializers import UserSerializer, UserCreateSerializer, UserUpdateSerializer


class UserViewSet(viewsets.ModelViewSet):
    """ViewSet for managing user accounts and profiles.
    
    This viewset provides endpoints for:
    - Retrieving the current authenticated user's profile
    - Updating the current user's profile information
    - Viewing other users (if permitted)
    """

    queryset = User.objects.all()
    serializer_class = UserSerializer

    def get_serializer_class(self):
        if self.action == "create":
            return UserCreateSerializer
        elif self.action in ["update", "partial_update"]:
            return UserUpdateSerializer
        return UserSerializer

    def get_permissions(self):
        if self.action == "create":
            return [AllowAny()]
        return [IsAuthenticated()]

    @extend_schema(
        tags=["Users"],
        summary="Get Current User Profile",
        description="Retrieve the profile information of the currently authenticated user.",
        responses={
            200: OpenApiResponse(
                description="Current user profile retrieved successfully",
                response=UserSerializer,
            ),
            401: OpenApiResponse(description="User not authenticated"),
        },
    )
    @action(detail=False, methods=["get"], permission_classes=[IsAuthenticated])
    def me(self, request):
        """Get current user profile.
        
        Returns the authenticated user's profile information including:
        - User ID
        - Email
        - Full name
        - Phone number
        - Avatar
        - Role (TURISTA, ADMIN_LOCAL, or SUPER_ADMIN)
        - Informed consent status
        - Account timestamps
        
        **Authentication:** Required (Bearer token)
        """
        serializer = self.get_serializer(request.user)
        return Response(serializer.data)

    @extend_schema(
        tags=["Users"],
        summary="Update Current User Profile",
        description="Update the profile information of the currently authenticated user.",
        request=UserUpdateSerializer,
        responses={
            200: OpenApiResponse(
                description="User profile updated successfully",
                response=UserSerializer,
            ),
            400: OpenApiResponse(description="Invalid input data"),
            401: OpenApiResponse(description="User not authenticated"),
        },
    )
    @action(
        detail=False, methods=["put", "patch"], permission_classes=[IsAuthenticated]
    )
    def update_profile(self, request):
        """Update current user profile.
        
        Allows users to update their profile information such as:
        - `first_name`: First name
        - `last_name`: Last name
        - `phone`: Phone number
        - `avatar`: Profile picture (multipart/form-data)
        
        You can update all fields or just some of them (PATCH request).
        
        **Authentication:** Required (Bearer token)
        
        **Request Methods:**
        - PUT: Full profile update (all fields)
        - PATCH: Partial profile update (only provided fields)
        """
        serializer = UserUpdateSerializer(request.user, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        serializer.save()
        return Response(serializer.data)
