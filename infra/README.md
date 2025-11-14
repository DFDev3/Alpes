# Alpes Andes - Infrastructure

Configuración de infraestructura para el proyecto Alpes Andes.

## 📁 Contenido

- `docker-compose.dev.yml` - Orquestación para desarrollo
- `docker-compose.prod.yml` - Orquestación para producción
- `nginx/` - Configuración de Nginx
- `mysql/` - Scripts de inicialización de MySQL

## 🚀 Uso Rápido

### Desarrollo

```bash
# Desde la raíz del proyecto
make dev

# O directamente
cd infra
cp .env.example .env
docker compose -f docker-compose.dev.yml up
```

### Producción

```bash
cd infra
cp .env.prod.example .env
# Editar .env con valores de producción
docker compose -f docker-compose.prod.yml up -d
```

## 🐳 Servicios

### Desarrollo

- **MySQL**: Puerto 3306
- **Backend (Django)**: Puerto 8000
- **Frontend (React)**: Puerto 3000

### Producción

- **MySQL**: Interno
- **Backend (Django)**: Interno (puerto 8000)
- **Frontend (React)**: Compilado en Nginx
- **Nginx**: Puertos 80 y 443

## 🔧 Comandos Útiles

```bash
# Ver logs
docker compose -f docker-compose.dev.yml logs -f

# Acceder a contenedor
docker compose -f docker-compose.dev.yml exec backend bash

# Detener servicios
docker compose -f docker-compose.dev.yml down

# Limpiar todo
docker compose -f docker-compose.dev.yml down -v
```

## 🌐 URLs

### Desarrollo

- Frontend: http://localhost:3000
- Backend API: http://localhost:8000/api/v1
- Admin: http://localhost:8000/admin
- API Docs: http://localhost:8000/api/docs/

### Producción (con Nginx)

- Todo: http://localhost o https://tudominio.com
- API: http://localhost/api/
- Admin: http://localhost/admin/

## 📋 Arquitectura

```
┌─────────────────┐
│     Nginx       │ (Puerto 80/443)
│  Reverse Proxy  │
└────────┬────────┘
         │
    ┌────┴────┐
    │         │
┌───▼───┐ ┌──▼──────┐
│ React │ │ Django  │
│  SPA  │ │   API   │
└───────┘ └────┬────┘
               │
          ┌────▼────┐
          │  MySQL  │
          └─────────┘
```

## 🔐 Seguridad

Antes de producción:

1. ✅ Cambiar todas las contraseñas en `.env`
2. ✅ Generar `SECRET_KEY` segura
3. ✅ Configurar SSL/HTTPS
4. ✅ Configurar firewall
5. ✅ Habilitar CORS solo para dominios específicos

## 📦 Volúmenes

- `mysql_data_*`: Datos de MySQL
- `backend_static`: Archivos estáticos Django
- `backend_media`: Archivos subidos por usuarios
- `web_build`: Build de React (producción)

## 🔄 Actualización

```bash
# Pull últimos cambios
git pull

# Rebuild y restart
docker compose -f docker-compose.prod.yml up -d --build

# Migrar BD si es necesario
docker compose -f docker-compose.prod.yml exec backend python manage.py migrate
```
