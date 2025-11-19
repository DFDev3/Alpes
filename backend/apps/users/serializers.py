from rest_framework import serializers
from .models import User


class UserSerializer(serializers.ModelSerializer):
    """Serializer for User model"""

    nombre = serializers.CharField(source="get_full_name", read_only=True)
    role = serializers.CharField(read_only=True)

    class Meta:
        model = User
        fields = (
            "id",
            "email",
            "nombre",
            "first_name",
            "last_name",
            "phone",
            "avatar",
            "role",
            "is_active",
            "consentimiento_informado",
            "created_at",
            "updated_at",
        )
        read_only_fields = ("id", "created_at", "updated_at")


class UserCreateSerializer(serializers.ModelSerializer):
    """Serializer for creating users"""

    password = serializers.CharField(
        write_only=True, required=True, style={"input_type": "password"}
    )
    password_confirm = serializers.CharField(
        write_only=True, required=True, style={"input_type": "password"}
    )
    nombre = serializers.CharField(write_only=True, required=False)
    consentimiento_informado = serializers.BooleanField(required=True)

    class Meta:
        model = User
        fields = (
            "email",
            "password",
            "password_confirm",
            "nombre",
            "first_name",
            "last_name",
            "phone",
            "consentimiento_informado",
        )

    def validate(self, attrs):
        if attrs["password"] != attrs["password_confirm"]:
            raise serializers.ValidationError(
                {"password": "Password fields didn't match."}
            )
        # Parse nombre into first_name and last_name if provided
        if "nombre" in attrs and attrs["nombre"]:
            nombre_parts = attrs["nombre"].strip().split(" ", 1)
            attrs["first_name"] = nombre_parts[0]
            if len(nombre_parts) > 1:
                attrs["last_name"] = nombre_parts[1]
        return attrs

    def create(self, validated_data):
        validated_data.pop("password_confirm")
        validated_data.pop("nombre", None)  # Remove nombre if present
        user = User.objects.create_user(**validated_data)
        return user


class UserUpdateSerializer(serializers.ModelSerializer):
    """Serializer for updating user profile"""
    
    avatar = serializers.CharField(required=False, allow_blank=True, allow_null=True)

    class Meta:
        model = User
        fields = (
            "first_name",
            "last_name",
            "phone",
            "avatar",
            "email",
            "consentimiento_informado",
        )
        extra_kwargs = {
            "email": {"required": False},
            "consentimiento_informado": {"required": False},
        }
    
    def update(self, instance, validated_data):
        # Handle avatar as a string path instead of file upload
        avatar_path = validated_data.pop('avatar', None)
        if avatar_path is not None:
            instance.avatar = avatar_path
        
        # Update other fields normally
        for attr, value in validated_data.items():
            setattr(instance, attr, value)
        
        instance.save()
        return instance
