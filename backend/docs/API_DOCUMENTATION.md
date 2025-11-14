# 📖 API Documentation Guide

## Overview

The Alpes Andes API uses **OpenAPI 3.0** (formerly Swagger) to provide interactive API documentation. This documentation is automatically generated from the code using `drf-spectacular`.

## 📍 Accessing the Documentation

### 1. **Swagger UI (Interactive)**
- **URL**: http://localhost:8000/api/docs/
- **Features**: Try out endpoints directly from your browser
- **Best for**: Testing and development

### 2. **ReDoc (Beautiful Documentation)**
- **URL**: http://localhost:8000/api/redoc/
- **Features**: Clean, user-friendly documentation
- **Best for**: Reading and understanding the API

### 3. **OpenAPI Schema (JSON)**
- **URL**: http://localhost:8000/api/schema/
- **Format**: Raw OpenAPI 3.0 specification
- **Best for**: Import into other tools (Postman, Insomnia, etc.)

---

## 🏗️ Understanding Views

### What are Views?

**Views** are Python files that contain the logic for your API endpoints. They handle:

- **Receiving requests** from clients
- **Processing business logic** (validation, database operations)
- **Returning responses** to clients

### Types of Views in Django REST Framework

#### 1. **Function-Based Views (FBV)**
Simple views using decorators:

```python
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated

@api_view(["POST"])
@permission_classes([IsAuthenticated])
def crear_alerta(request):
    """Create a new safety alert"""
    # Your logic here
    return Response(data, status=status.HTTP_201_CREATED)
```

**Used for**: Simple endpoints with one or two actions

#### 2. **Class-Based Views (CBV) - ViewSets**
More powerful and DRY approach:

```python
from rest_framework import viewsets

class RutaViewSet(viewsets.ModelViewSet):
    """ViewSet for managing hiking routes"""
    queryset = Ruta.objects.all()
    serializer_class = RutaSerializer
    
    def list(self, request):
        """GET /api/v1/rutas - List all routes"""
        return Response(serializer.data)
    
    def retrieve(self, request, pk=None):
        """GET /api/v1/rutas/:id - Get route details"""
        return Response(serializer.data)
```

**Used for**: Full CRUD operations (Create, Read, Update, Delete)

### View Files in Your Project

Your project has views in:
- `apps/authentication/views.py` - Login, register, logout
- `apps/users/views.py` - User profile management
- `apps/routes/views.py` - Route listings and details
- `apps/alerts/views.py` - Alert creation and deletion
- `apps/experiences/views.py` - User experience/rating management
- `apps/admin_management/views.py` - Admin operations

---

## 🔐 Authentication & Permissions

### Authentication Types

#### 1. **JWT Bearer Token** (Recommended)
Used for most endpoints that require authentication.

```bash
# Get token
curl -X POST http://localhost:8000/api/v1/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "password123"
  }'

# Response:
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}

# Use token in requests
curl -X GET http://localhost:8000/api/v1/users/me/ \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

#### 2. **No Authentication**
Public endpoints that don't require a token:
- List routes
- Route details

### Permission Types

| Permission | Description | Roles |
|-----------|-------------|-------|
| **AllowAny** | No authentication needed | Everyone |
| **IsAuthenticated** | User must be logged in | All logged-in users |
| **IsSuperAdmin** | Only super administrators | SUPER_ADMIN only |
| **IsAdminLocal** | Local administrators | ADMIN_LOCAL only |
| **IsAdminLocalOrSuperAdmin** | Either admin role | ADMIN_LOCAL, SUPER_ADMIN |

### User Roles

Your system has three roles:

| Role | Description | Permissions |
|------|-------------|-------------|
| **TURISTA** | Regular tourists/hikers | Create alerts, submit experiences, view routes |
| **ADMIN_LOCAL** | Local administrators | Manage routes in their region, verify alerts, view reports |
| **SUPER_ADMIN** | System administrators | Full system access, user management, all operations |

---

## 📝 Making Requests

### Headers Required

Most requests should include these headers:

```
Content-Type: application/json
Authorization: Bearer YOUR_TOKEN_HERE
```

### Example: Create an Alert

```bash
curl -X POST http://localhost:8000/api/v1/alertas/ \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: multipart/form-data" \
  -F "data='{\"ruta_id\": \"...\", \"tipo\": \"accidente\", ...}'" \
  -F "imagenes=@photo.jpg"
```

### Common HTTP Status Codes

| Status | Meaning |
|--------|---------|
| **200** | OK - Request successful |
| **201** | Created - Resource created |
| **204** | No Content - Success (empty response) |
| **400** | Bad Request - Invalid input |
| **401** | Unauthorized - Need authentication |
| **403** | Forbidden - No permission |
| **404** | Not Found - Resource doesn't exist |
| **500** | Server Error - Internal error |

---

## 🔍 How Documentation Works

### Automatic Documentation Generation

The documentation is automatically generated from your code using decorators:

```python
from drf_spectacular.utils import extend_schema, OpenApiResponse

@extend_schema(
    tags=["Users"],                          # Group endpoint in docs
    summary="Get Current User",              # Short title
    description="Retrieve user profile",     # Detailed description
    responses={
        200: OpenApiResponse(
            description="User retrieved",
            response=UserSerializer,
        ),
        401: OpenApiResponse(description="Not authenticated"),
    },
)
@action(detail=False, methods=["get"])
def me(self, request):
    """Get current user profile.
    
    This docstring also appears in the documentation!
    """
    return Response(UserSerializer(request.user).data)
```

### What Gets Documented

✅ **Automatically documented:**
- HTTP method (GET, POST, PUT, DELETE)
- Endpoint URL and path parameters
- Required authentication
- Request body schema
- Response schemas for different status codes
- Query parameters and filters
- Permissions required

✅ **From your code:**
- Docstrings (triple-quoted text)
- Serializer fields
- Model fields
- Permission classes
- Custom decorators

---

## 🛠️ Best Practices

### 1. **Always Document Your Endpoints**

```python
@extend_schema(
    tags=["Routes"],
    summary="List Routes",
    description="Get all available hiking routes with optional filters"
)
def list(self, request):
    """List all routes.
    
    Supports filtering by:
    - `search`: Route name
    - `dificultad`: Difficulty level
    
    **Authentication:** Not required
    """
```

### 2. **Use Meaningful Tags**
Group related endpoints together:
- `Authentication` - login, register, logout
- `Users` - user profile operations
- `Routes` - route browsing
- `Alerts` - alert management
- `Admin` - administrative operations

### 3. **Include Request/Response Examples**

```python
responses={
    200: OpenApiResponse(
        description="Success",
        examples={
            "application/json": {
                "id": "123",
                "nombre": "Route Name",
                "dificultad": "moderada"
            }
        }
    )
}
```

### 4. **Document Permissions Clearly**

```python
"""
Get user profile.

**Authentication:** Required (Bearer token)
**Permission:** Any authenticated user
"""
```

### 5. **Test in Swagger UI**
- Go to http://localhost:8000/api/docs/
- Click "Try it out" on any endpoint
- Fill in the parameters
- Click "Execute"

---

## 🔄 Token Management

### Token Lifecycle

1. **User registers** or **logs in**
   - Receives `access_token` (valid 1 hour)
   - Receives `refresh_token` (valid 7 days)

2. **Make API requests**
   - Include `access_token` in Authorization header

3. **Token expires**
   - Use `refresh_token` to get new `access_token`

4. **Logout**
   - Send `refresh_token` to logout endpoint
   - Token gets blacklisted

### Refresh Token Example

```bash
# When access token expires
curl -X POST http://localhost:8000/api/v1/auth/refresh/ \
  -H "Content-Type: application/json" \
  -d '{
    "refresh_token": "YOUR_REFRESH_TOKEN"
  }'

# Get new access token
{
  "token": "new_access_token...",
  "refresh_token": "new_refresh_token..."
}
```

---

## 📊 Endpoint Categories

### Authentication Endpoints
- `POST /api/v1/auth/register/` - Register new user
- `POST /api/v1/auth/login/` - Get JWT tokens
- `POST /api/v1/auth/refresh/` - Refresh access token
- `POST /api/v1/auth/logout/` - Logout and blacklist token

### User Endpoints
- `GET /api/v1/users/me/` - Get current user profile
- `PUT/PATCH /api/v1/users/update_profile/` - Update profile

### Route Endpoints
- `GET /api/v1/rutas/` - List all routes
- `GET /api/v1/rutas/:id/` - Get route details

### Alert Endpoints
- `POST /api/v1/alertas/` - Create alert
- `DELETE /api/v1/alertas/:id/` - Delete alert

### Admin Endpoints
- `GET /api/v1/admin/dashboard/` - Dashboard stats
- `GET /api/v1/admin/reportes/` - Generate reports
- (See Contrato_API.md for full admin endpoints)

---

## 🐛 Debugging Tips

### View Formatted Responses in Browser
Add `?format=json` or `?format=browsable` to any API URL:
```
http://localhost:8000/api/v1/rutas/?format=json
http://localhost:8000/api/v1/rutas/?format=browsable
```

### Use the Django Shell
```bash
python manage.py shell
>>> from apps.users.models import User
>>> User.objects.all()
```

### Enable Logging
Check `logs/django.log` for detailed request/response logs

### Use API Client Tools
- **Postman** - Desktop app, great for testing
- **Insomnia** - Similar to Postman
- **VS Code REST Client** - Lightweight extension
- **Thunder Client** - VS Code extension

---

## 📚 Additional Resources

- [Django REST Framework Docs](https://www.django-rest-framework.org/)
- [drf-spectacular Docs](https://drf-spectacular.readthedocs.io/)
- [OpenAPI Specification](https://swagger.io/specification/)
- [JWT Authentication](https://django-rest-framework-simplejwt.readthedocs.io/)

---

## 🎯 Next Steps

1. **Try the Swagger UI**: http://localhost:8000/api/docs/
2. **Register a test user**: POST to `/auth/register/`
3. **Login**: POST to `/auth/login/` to get tokens
4. **Browse routes**: GET `/rutas/` (no auth needed)
5. **Update your profile**: PATCH `/users/update_profile/` (auth required)

---

**Questions?** Check the docstrings in the view files or review the API schema at `/api/schema/`

