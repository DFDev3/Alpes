# 🏔️ Alpes Andes

Plataforma completa para gestión Alpes Andes con backend Django, frontend React y aplicación móvil.

## 🚀 Stack Tecnológico

### Backend

- **Django 4.2+** - Framework web
- **Django REST Framework** - API REST
- **MySQL 8.0** - Base de datos
- **JWT** - Autenticación
- **Docker** - Containerización

### Frontend

- **React 18** - SPA
- **React Router** - Navegación
- **Axios** - Cliente HTTP

### Infraestructura

- **Docker Compose** - Orquestación
- **Nginx** - Reverse proxy / Servidor web
- **Gunicorn** - WSGI server

## 📁 Estructura del Proyecto

```
alpes_andes/
├── backend/           # Django REST API
├── web/              # React SPA
├── mobile/           # App móvil (React Native/Flutter)
├── infra/            # Docker Compose & Nginx
│   ├── docker-compose.dev.yml
│   ├── docker-compose.prod.yml
│   ├── nginx/
│   └── mysql/
├── docs/             # Documentación
├── Makefile          # Comandos principales
└── README.md
```

## 🏃 Inicio Rápido

### Prerrequisitos

- Docker (versión moderna con `docker compose` integrado)
- Make (opcional pero recomendado)

### Setup Inicial

```bash
# 1. Clonar repositorio
git clone <repo-url>
cd alpes_andes

# 2. Inicializar proyecto
make init

# 3. Levantar entorno de desarrollo
make dev

# O con setup completo (incluye superuser)
make setup
```

### Sin Make

```bash
# Copiar variables de entorno
cp infra/.env.example infra/.env
cp backend/.env.example backend/.env

# Levantar servicios
cd infra
docker-compose -f docker-compose.dev.yml up --build
```

## 🌐 URLs de Desarrollo

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:8000/api/v1
- **Django Admin**: http://localhost:8000/admin
- **API Docs (Swagger)**: http://localhost:8000/api/docs/
- **API Docs (Redoc)**: http://localhost:8000/api/redoc/
- **MySQL**: localhost:3306

### Credenciales por Defecto

- **Email**: admin@alpesandes.com
- **Password**: admin123

## 📖 Comandos Principales (Makefile)

```bash
# Desarrollo
make dev              # Iniciar entorno de desarrollo
make dev-d            # Iniciar en modo detached
make stop             # Detener todos los servicios
make restart          # Reiniciar servicios

# Base de Datos
make migrate          # Ejecutar migraciones
make makemigrations   # Crear migraciones
make db-backup        # Backup de BD
make db-reset         # Reset BD (¡cuidado!)

# Logs
make logs             # Ver todos los logs
make logs-backend     # Ver logs del backend
make logs-frontend    # Ver logs del frontend

# Shell
make shell-backend    # Acceder al contenedor backend
make shell-django     # Django shell
make shell-mysql      # MySQL shell

# Testing
make test             # Tests del backend
make test-cov         # Tests con cobertura
make test-frontend    # Tests del frontend

# Producción
make prod             # Levantar en producción
make prod-build       # Build de producción

# Utilidades
make status           # Estado de contenedores
make clean            # Limpiar todo
make help             # Ver todos los comandos
```

## 🧪 Testing

```bash
# Backend
make test
make test-cov

# Frontend
make test-frontend

# O manualmente
cd backend
pytest
```

## 📚 Documentación

- [Backend README](./backend/README.md)
- [Frontend README](./web/README.md)
- [Infra README](./infra/README.md)
- [API Documentation](http://localhost:8000/api/docs/)

## 🚀 Deployment

### Producción

```bash
# 1. Configurar variables de entorno
cp infra/.env.prod.example infra/.env
# Editar infra/.env con valores reales

# 2. Build y deploy
make prod

# 3. Migrar BD
cd infra
docker compose -f docker-compose.prod.yml exec backend python manage.py migrate

# 4. Crear superuser
docker compose -f docker-compose.prod.yml exec backend python manage.py createsuperuser
```

### Con SSL/HTTPS

1. Obtener certificados (Let's Encrypt recomendado)
2. Colocar en `infra/nginx/ssl/`
3. Descomentar configuración SSL en `infra/nginx/conf.d/default.conf`
4. Reiniciar Nginx

## 🔐 Seguridad

Antes de producción:

- [ ] Cambiar `SECRET_KEY` en `.env`
- [ ] Usar contraseñas fuertes para BD
- [ ] Configurar `ALLOWED_HOSTS`
- [ ] Configurar CORS apropiadamente
- [ ] Habilitar HTTPS/SSL
- [ ] Configurar firewall
- [ ] Revisar permisos de archivos
- [ ] Configurar backup automático

## 🏗️ Arquitectura

```
┌──────────────────────────────────────────┐
│              NGINX (80/443)              │
│         Reverse Proxy + Static           │
└────────────┬─────────────────────────────┘
             │
    ┌────────┴────────┐
    │                 │
┌───▼────────┐  ┌────▼─────────┐
│   React    │  │   Django     │
│    SPA     │  │  REST API    │
│  (Port 80) │  │  (Port 8000) │
└────────────┘  └──────┬───────┘
                       │
                  ┌────▼─────┐
                  │  MySQL   │
                  │  (3306)  │
                  └──────────┘
```

## 🛠️ Desarrollo

### Crear nueva app Django

```bash
make startapp NAME=myapp
```

### Agregar dependencia Python

```bash
# Editar backend/requirements/base.txt
make install-backend
```

### Agregar dependencia React

```bash
# Editar web/package.json
make install-frontend
```

## 🐛 Troubleshooting

### El backend no conecta a MySQL

```bash
# Verificar que MySQL esté corriendo
make status

# Ver logs de MySQL
make logs-mysql

# Esperar a que MySQL esté listo (el script lo hace automáticamente)
```

### Puerto ya en uso

```bash
# Cambiar puertos en infra/docker-compose.dev.yml
# O detener servicio que usa el puerto
sudo lsof -i :8000
```

### Problemas con migraciones

```bash
make db-reset
```

## 📝 Convenciones

- Commits: Conventional Commits
- Branches: feature/, bugfix/, hotfix/
- Python: PEP 8, Black, isort
- JavaScript: ESLint, Prettier

## 👥 Equipo

- Backend: Django REST Framework
- Frontend: React
- DevOps: Docker, Nginx

## 📄 Licencia

Privado y Confidencial

---

**¿Necesitas ayuda?** Consulta `make help` o la documentación en `/docs`
