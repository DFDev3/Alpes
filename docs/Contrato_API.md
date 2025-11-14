# Contrato de API - Aplicación de Senderismo

Este documento define los endpoints de la API REST para la aplicación de senderismo, cubriendo tanto la aplicación móvil (Turistas) como la aplicación web (Administración).

## Encabezado de Autenticación

Todos los endpoints que requieren autenticación (marcados como "Requerida") esperan un token JWT en el encabezado `Authorization`.

`Authorization: Bearer <jwt.ey...token>`

## Módulo 1: Autenticación (Auth)

Endpoints públicos para el registro e inicio de sesión.

### 1. `POST /api/v1/auth/register`

**Descripción:** Registra un nuevo usuario turista [Source 17].

**Autenticación:** Pública.

**Body (application/json):**

```json
{
  "nombre": "Juan Turista",
  "email": "juan@turista.com",
  "password": "password_seguro_123",
  "consentimiento_informado": true
}
```

**Response (201 - Created):**

```json
{
  "turista_id": "a1b2c3d4-...",
  "nombre": "Juan Turista",
  "email": "juan@turista.com",
  "token": "jwt.ey...token"
}
```

### 2. `POST /api/v1/auth/login`

**Descripción:** Autentica a un turista o un administrador.

**Autenticación:** Pública.

**Body (application/json):**

```json
{
  "email": "juan@turista.com",
  "password": "password_seguro_123"
}
```

**Response (200 - OK):**

```json
{
  "user_id": "a1b2c3d4-...",
  "nombre": "Juan Turista",
  "email": "juan@turista.com",
  "role": "TURISTA", // o "SUPER_ADMIN" o "ADMIN_LOCAL"
  "token": "jwt.ey...token",
  "refresh_token": "jwt.refresh.ey...token"
}
```

### 3. `POST /api/v1/auth/refresh`

**Descripción:** Obtiene un nuevo token JWT usando el refresh token.

**Autenticación:** Pública.

**Body (application/json):**

```json
{
  "refresh_token": "jwt.refresh.ey...token"
}
```

**Response (200 - OK):**

```json
{
  "token": "jwt.ey...new_token",
  "refresh_token": "jwt.refresh.ey...new_refresh_token"
}
```

## Módulo 2: Contenido Principal (Rutas - App Móvil)

Endpoints públicos para que la app móvil descargue los datos para el modo offline.

### 1. `GET /api/v1/rutas`

**Descripción:** Obtiene una lista simplificada de todas las rutas disponibles [Source 19].

**Autenticación:** Pública.

**Query Params:**

`?lang=es` (Opcional: `en`, `fr`. Para el nombre).

**Response (200 - OK):**

```json
[
  {
    "ruta_id": "r1-uuid-...",
    "nombre": "Ruta de los Santos",
    "dificultad": "DIFICIL",
    "distancia_km": 12.5,
    "duracion_horas": 4.5,
    "imagen_portada_url": "https://.../imagen_principal.jpg"
  }
]
```

### 2. `GET /api/v1/rutas/:id`

**Descripción:** Obtiene toda la información de una ruta para la sincronización offline (detalles, galería, servicios, conectividad y alertas).

**Autenticación:** Pública.

**Path Params:**

`id`: `r1-uuid-...` (El UUID de la ruta)

**Response (200 - OK):**

```json
{
  "ruta_id": "r1-uuid-...",
  "nombre_i18n": { "es": "...", "en": "...", "fr": "..." },
  "descripcion_i18n": { "es": "...", "en": "...", "fr": "..." },
  "dificultad": "DIFICIL",
  "distancia_km": 12.5,
  "duracion_horas": 4.5,
  "geofence_polygon": { /* GeoJSON */ },
  "galeria": [
    { "imagen_url": "https://.../foto1.jpg", "orden": 1 }
  ],
  "servicios": [
    {
      "servicio_id": "s1-uuid-...",
      "nombre_i18n": { "es": "Policía Zapatoca", ... },
      "tipo_servicio": "POLICIA",
      "telefono": "123",
      "latitud": 7.123,
      "longitud": -73.456
    }
  ],
  "conectividad": [
    {
      "latitud": 7.120,
      "longitud": -73.450,
      "operador": "CLARO",
      "nivel_senal": 4,
      "tecnologia": "4G"
    }
  ],
  "alertas_en_ruta": [
    {
      "alerta_id": "a1-uuid-...",
      "tipo_alerta": "OBSTACULO",
      "descripcion_texto": "Árbol caído.",
      "latitud": 7.122,
      "longitud": -73.452,
      "fecha_creacion": "2025-11-10T09:00:00Z"
    }
  ]
}
```

## Módulo 3: Reportes de Usuario (App Móvil)

Endpoints para que la app móvil suba reportes cuando recupere la conexión.

### 1. `POST /api/v1/alertas`

**Descripción:** Sube un nuevo reporte de alerta (obstáculo, queja, etc.), opcionalmente con imágenes [Source 17].

**Autenticación:** Requerida (Turista).

**Body (multipart/form-data):**

**Campo 1 (JSON):** `data`
```json
{
  "ruta_id": "r1-uuid-...",
  "tipo_alerta": "OBSTACULO",
  "descripcion_texto": "Hay un árbol caído bloqueando el camino.",
  "latitud": 7.12345,
  "longitud": -73.45678,
  "fecha_creacion_local": "2025-11-13T09:30:00-05:00"
}
```

**Campo 2 (Archivos, Opcional):** `imagenes` -> `[archivo1.jpg, archivo2.jpg]`

**Response (201 - Created):**

```json
{
  "alerta_id": "a1-uuid-...",
  "estado_alerta": "NUEVA",
  "imagenes": [
    { "imagen_url": "https://.../a1-uuid-.../img1.jpg" }
  ],
  ...
}
```

### 2. `DELETE /api/v1/alertas/:id`

**Descripción:** Elimina una alerta (solo por el turista que la creó o por un administrador).

**Autenticación:** Requerida (Turista o Admin).

**Response (204 - No Content):**

### 3. `POST /api/v1/experiencias`

**Descripción:** Sube una nueva experiencia, incluyendo texto, calificación e imágenes (opcionales) en una sola solicitud [Source 17].

**Autenticación:** Requerida (Turista).

**Body (multipart/form-data):**

**Campo 1 (JSON):** `data`

```json
{
  "ruta_id": "r1-uuid-...",
  "texto_experiencia": "¡La vista desde este mirador es increíble!",
  "calificacion": 5,
  "latitud": 7.12500,
  "longitud": -73.45800,
  "fecha_creacion_local": "2025-11-13T10:15:00-05:00"
}
```

**Campo 2 (Archivos, Opcional):** `imagenes` -> `[archivo1.jpg, archivo2.jpg]`

**Response (201 - Created):**

```json
{
  "experiencia_id": "e1-uuid-...",
  "texto_experiencia": "¡La vista desde este mirador es increíble!",
  "calificacion": 5,
  "imagenes": [
    { "imagen_url": "https://.../e1-uuid-.../img1.jpg" },
    { "imagen_url": "https://.../e1-uuid-.../img2.jpg" }
  ]
}
```

## Módulo 4: Administración - Gestión de Contenido (Web)

Endpoints para que los Administradores gestionen el contenido de la plataforma [Source 19].

**Autenticación:** Requerida (SUPER_ADMIN o ADMIN_LOCAL).

### 1. `POST /api/v1/admin/rutas`

**Descripción:** Crea una nueva ruta (solo Super Admin).

**Autenticación:** Requerida (SUPER_ADMIN).

**Body (application/json):** (Objeto de ruta completo)

**Response (201 - Created):** (El objeto de ruta creado)

### 2. `PUT /api/v1/admin/rutas/:id`

**Descripción:** Actualiza una ruta existente (Super Admin) o datos limitados (Admin Local de esa ruta).

**Autenticación:** Requerida (Admin).

**Body (application/json):** (Campos a actualizar)

**Response (200 - OK):** (El objeto de ruta actualizado)

### 3. (Otros Endpoints CRUD)

- `DELETE /api/v1/admin/rutas/:id` (Solo SUPER_ADMIN)
- `POST /api/v1/admin/rutas/:id/servicios` (Añadir un servicio a una ruta)
- `PUT /api/v1/admin/servicios/:servicio_id` (Editar un servicio)
- `DELETE /api/v1/admin/servicios/:servicio_id` (Eliminar un servicio)
- `POST /api/v1/admin/rutas/:id/conectividad` (Subir datos de conectividad oficial)

## Módulo 3.5: Búsqueda de Servicios

Endpoint público para buscar servicios y contactos de emergencia.

### `GET /api/v1/servicios/buscar`

**Descripción:** Busca servicios por tipo y proximidad geográfica.

**Autenticación:** Pública.

**Query Params:**

- `?tipo=POLICIA` (Opcional: `HOSPITAL`, `BOMBEROS`, `RESTAURANTE`, `HOTEL`)
- `?cerca_de_lat=7.123` (Latitud del punto de búsqueda)
- `?cerca_de_lng=-73.456` (Longitud del punto de búsqueda)
- `?radio_km=5` (Opcional: radio de búsqueda en kilómetros, por defecto 5 km)

**Response (200 - OK):**

```json
[
  {
    "servicio_id": "s1-uuid-...",
    "nombre_i18n": { "es": "Policía Zapatoca", ... },
    "tipo_servicio": "POLICIA",
    "telefono": "123",
    "enlace_web": "https://...",
    "latitud": 7.123,
    "longitud": -73.456,
    "distancia_km": 2.5
  }
]
```

## Módulo 5: Administración - Gestión de Reportes (Web)

Endpoints para que los administradores vean y gestionen las alertas y experiencias enviadas por los usuarios.

### 1. `GET /api/v1/admin/alertas`

**Descripción:** Obtiene la lista de alertas. Un SUPER_ADMIN ve todo. Un ADMIN_LOCAL solo ve las alertas de sus rutas asignadas [Source 19].

**Autenticación:** Requerida (Admin).

**Query Params:** `?estado=NUEVA`, `?ruta_id=...`, `?page=1&limit=50`

**Response (200 - OK):**

```json
{
  "data": [
    {
      "alerta_id": "a1-uuid-...",
      "ruta_nombre": "Ruta de los Santos",
      "turista_nombre": "Juan Turista",
      "tipo_alerta": "OBSTACULO",
      "descripcion_texto": "Árbol caído.",
      "estado_alerta": "NUEVA",
      "fecha_creacion": "2025-11-13T14:31:00Z"
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 50,
    "total": 150,
    "total_pages": 3
  }
}
```

### 2. `PUT /api/v1/admin/alertas/:id`

**Descripción:** Actualiza el estado de una alerta (ej: marcar como resuelta).

**Autenticación:** Requerida (Admin).

**Body (application/json):**

```json
{
  "estado_alerta": "RESUELTA"
}
```

**Response (200 - OK):** (La alerta actualizada)

**Nota:** El `admin_id` que realiza la actualización se captura automáticamente del token JWT.

### 3. `GET /api/v1/admin/experiencias`

**Descripción:** Obtiene la lista de experiencias y valoraciones [Source 20]. (Filtrado por rol de admin, igual que las alertas).

**Autenticación:** Requerida (Admin).

**Query Params:** `?ruta_id=...`, `?page=1&limit=50`

**Response (200 - OK):**

```json
{
  "data": [
    {
      "experiencia_id": "e1-uuid-...",
      "ruta_nombre": "Ruta de los Santos",
      "turista_nombre": "Juan Turista",
      "texto_experiencia": "¡La vista desde este mirador es increíble!",
      "calificacion": 5,
      "fecha_creacion": "2025-11-13T10:15:00Z"
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 50,
    "total": 200,
    "total_pages": 4
  }
}
```

### 4. `DELETE /api/v1/admin/experiencias/:id`

**Descripción:** Elimina una experiencia (ej: por contenido inapropiado).

**Autenticación:** Requerida (Admin).

**Response (204 - No Content):**

## Módulo 6: Administración - Gestión de Usuarios (Web)

Endpoints exclusivos del Super Admin para gestionar cuentas de "Administrador Local".

### 1. `GET /api/v1/admin/usuarios`

**Descripción:** Obtiene la lista de todos los administradores locales.

**Autenticación:** Requerida (SUPER_ADMIN).

**Query Params:** `?page=1&limit=50`

**Response (200 - OK):**

```json
{
  "data": [
    {
      "admin_id": "admin-uuid-...",
      "nombre": "Alcaldía de Zapatoca",
      "email": "admin@zapatoca.com",
      "role": "ADMIN_LOCAL",
      "fecha_creacion": "2025-11-01T00:00:00Z",
      "rutas_asignadas": ["r1-uuid-...", "r2-uuid-..."]
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 50,
    "total": 5,
    "total_pages": 1
  }
}
```

### 2. `POST /api/v1/admin/usuarios`

**Descripción:** Crea una nueva cuenta de ADMIN_LOCAL [Source 19].

**Autenticación:** Requerida (SUPER_ADMIN).

**Body (application/json):**

```json
{
  "nombre": "Alcaldía de Zapatoca",
  "email": "admin@zapatoca.com",
  "password": "password_temporal_123",
  "role": "ADMIN_LOCAL"
}
```

**Response (201 - Created):** (El objeto del nuevo admin)

### 3. `POST /api/v1/admin/usuarios/:id/permisos`

**Descripción:** Asigna una ruta a un ADMIN_LOCAL (Crea una entrada en `Admin_Rutas_Permisos`).

**Autenticación:** Requerida (SUPER_ADMIN).

**Body (application/json):**

```json
{
  "ruta_id": "r1-uuid-..."
}
```

**Response (201 - Created):**

```json
{
  "permiso_id": "p1-uuid-...",
  "admin_id": "admin-zapatoca-uuid",
  "ruta_id": "r1-uuid-..."
}
```

### 4. (Otros Endpoints)

- `DELETE /api/v1/admin/usuarios/:id/permisos/:ruta_id` (Quitar permiso).

## Módulo 7: Administración - Dashboards y Reportes (Web)

Endpoints para popular el dashboard y descargar informes.

### 1. `GET /api/v1/admin/dashboard`

**Descripción:** Obtiene las métricas para el dashboard estadístico [Source 19]. Filtrado automáticamente por rol (Global para Super Admin, por ruta para Admin Local).

**Autenticación:** Requerida (Admin).

**Response (200 - OK):**

```json
{
  "total_turistas": 1200,
  "total_alertas_nuevas": 15,
  "calificacion_promedio": 4.2,
  "alertas_por_tipo": [
    { "tipo": "OBSTACULO", "cantidad": 8 },
    { "tipo": "QUEJA", "cantidad": 5 }
  ],
  "rutas_mas_visitadas": [ ... ]
}
```

### 2. `GET /api/v1/admin/reportes`

**Descripción:** Genera y descarga un informe en PDF o Excel [Source 19].

**Autenticación:** Requerida (Admin).

**Query Params:**

- `?formato=excel` (o `pdf`)
- `?tipo=alertas` (o `experiencias`)
- `?fecha_inicio=2025-10-01`
- `?fecha_fin=2025-11-13`

**Response (200 - OK):**

El servidor responde con el archivo (ej: `Content-Type: application/vnd.ms-excel`).