from rest_framework.permissions import BasePermission
from apps.users.models import User


class IsOwner(BasePermission):
    """
    Custom permission to only allow owners of an object to access it.
    """

    def has_object_permission(self, request, view, obj):
        # Check if object has owner attribute
        if hasattr(obj, "user"):
            return obj.user == request.user
        if hasattr(obj, "owner"):
            return obj.owner == request.user
        if hasattr(obj, "turista"):
            return obj.turista == request.user
        # If object is the user itself
        return obj == request.user


class IsOwnerOrReadOnly(BasePermission):
    """
    Custom permission to only allow owners to edit an object.
    Read-only for others.
    """

    def has_object_permission(self, request, view, obj):
        # Read permissions allowed for any request
        if request.method in ["GET", "HEAD", "OPTIONS"]:
            return True

        # Write permissions only for owner
        if hasattr(obj, "user"):
            return obj.user == request.user
        if hasattr(obj, "owner"):
            return obj.owner == request.user
        if hasattr(obj, "turista"):
            return obj.turista == request.user
        return obj == request.user


class IsAdminOrReadOnly(BasePermission):
    """
    Custom permission to only allow admins to edit.
    Read-only for others.
    """

    def has_permission(self, request, view):
        if request.method in ["GET", "HEAD", "OPTIONS"]:
            return True
        return request.user and request.user.is_staff


class IsAdmin(BasePermission):
    """Permission to check if user is admin (SUPER_ADMIN or ADMIN_LOCAL)"""

    def has_permission(self, request, view):
        return (
            request.user
            and request.user.is_authenticated
            and request.user.role in [User.Role.SUPER_ADMIN, User.Role.ADMIN_LOCAL]
        )


class IsSuperAdmin(BasePermission):
    """Permission to check if user is SUPER_ADMIN"""

    def has_permission(self, request, view):
        return (
            request.user
            and request.user.is_authenticated
            and request.user.role == User.Role.SUPER_ADMIN
        )


class IsAdminLocalOrSuperAdmin(BasePermission):
    """Permission for ADMIN_LOCAL to access only assigned routes, SUPER_ADMIN can access all"""

    def has_permission(self, request, view):
        if not request.user or not request.user.is_authenticated:
            return False

        if request.user.role == User.Role.SUPER_ADMIN:
            return True

        if request.user.role == User.Role.ADMIN_LOCAL:
            return True

        return False

    def has_object_permission(self, request, view, obj):
        if request.user.role == User.Role.SUPER_ADMIN:
            return True

        if request.user.role == User.Role.ADMIN_LOCAL:
            # Check if admin has permission for this route
            from apps.admin_management.models import AdminRutaPermiso

            if hasattr(obj, "ruta"):
                ruta = obj.ruta
            elif hasattr(obj, "id"):  # obj is a Ruta
                ruta = obj
            else:
                return False

            return AdminRutaPermiso.objects.filter(
                admin=request.user, ruta=ruta
            ).exists()

        return False
