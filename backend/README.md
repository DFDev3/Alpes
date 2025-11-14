# Alpes Andes - Django Backend

Backend API para la aplicación web y móvil de Alpes Andes, construido con Django REST Framework.

## 🚀 Tecnologías

- **Django 4.2+** - Framework web
- **Django REST Framework** - API REST
- **MySQL 8.0** - Base de datos
- **JWT** - Autenticación
- **Docker & Docker Compose** - Containerización
- **pytest** - Testing

## 📁 Estructura del Proyecto

```
backend/
├── apps/                    # Aplicaciones Django
│   ├── users/              # Gestión de usuarios
│   └── authentication/     # Autenticación JWT
├── config/                 # Configuración principal
│   └── settings/           # Settings por entorno
├── common/                 # Código compartido
├── core/                   # Funcionalidad core
├── requirements/           # Dependencias
├── static/                 # Archivos estáticos
├── media/                  # Archivos de usuarios
└── templates/              # Templates
```

## 🔧 Configuración Local (con Docker)

### Prerrequisitos

- Docker
- Docker Compose

### Instalación

1. **Clonar el repositorio**

```bash
cd backend
```

2. **Crear archivo .env**

```bash
cp .env.example .env
```

3. **Construir y levantar contenedores (Development)**

```bash
docker-compose -f docker-compose.dev.yml up --build
```

4. **La API estará disponible en:**

- API: http://localhost:8000
- Admin: http://localhost:8000/admin
- Docs: http://localhost:8000/api/docs/
- Redoc: http://localhost:8000/api/redoc/

### Credenciales por defecto

- Email: `admin@alpesandes.com`
- Password: `admin123`

## 🧪 Testing

```bash
# Ejecutar tests
docker-compose -f docker-compose.dev.yml exec backend pytest

# Con cobertura
docker-compose -f docker-compose.dev.yml exec backend pytest --cov

# Tests específicos
docker-compose -f docker-compose.dev.yml exec backend pytest apps/users/tests/
```

## 📝 Comandos Útiles

```bash
# Crear migraciones
docker-compose -f docker-compose.dev.yml exec backend python manage.py makemigrations

# Aplicar migraciones
docker-compose -f docker-compose.dev.yml exec backend python manage.py migrate

# Crear superuser
docker-compose -f docker-compose.dev.yml exec backend python manage.py createsuperuser

# Shell de Django
docker-compose -f docker-compose.dev.yml exec backend python manage.py shell

# Acceder a MySQL
docker-compose -f docker-compose.dev.yml exec mysql mysql -u root -p
```

## 🚀 Producción

```bash
# Configurar variables de entorno en .env
cp .env.example .env
# Editar .env con valores de producción

# Levantar en producción
docker-compose -f docker-compose.prod.yml up -d
```

## 📚 API Endpoints

### Autenticación

- `POST /api/v1/auth/register/` - Registro de usuario
- `POST /api/v1/auth/login/` - Login (obtener JWT)
- `POST /api/v1/auth/refresh/` - Refrescar token
- `POST /api/v1/auth/logout/` - Logout

### Usuarios

- `GET /api/v1/users/` - Lista de usuarios
- `POST /api/v1/users/` - Crear usuario
- `GET /api/v1/users/{id}/` - Detalle de usuario
- `PUT /api/v1/users/{id}/` - Actualizar usuario
- `DELETE /api/v1/users/{id}/` - Eliminar usuario
- `GET /api/v1/users/me/` - Perfil del usuario actual
- `PUT /api/v1/users/update_profile/` - Actualizar perfil

## 🔐 Autenticación

Todas las rutas (excepto register y login) requieren autenticación JWT.

**Ejemplo:**

```bash
# Login
curl -X POST http://localhost:8000/api/v1/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{"email": "user@example.com", "password": "password123"}'

# Usar token en requests
curl http://localhost:8000/api/v1/users/me/ \
  -H "Authorization: Bearer <your_access_token>"
```

## 🛠️ Desarrollo

### Crear nueva app

```bash
docker-compose -f docker-compose.dev.yml exec backend python manage.py startapp nombre_app apps/
```

### Code Style

```bash
# Black (formateo)
black .

# isort (ordenar imports)
isort .

# flake8 (linting)
flake8 .
```

## 📖 Documentación

- Swagger UI: http://localhost:8000/api/docs/
- ReDoc: http://localhost:8000/api/redoc/
- Schema JSON: http://localhost:8000/api/schema/

## 🤝 Contribuir

1. Fork el proyecto
2. Crea tu feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push al branch (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto es privado y confidencial.
