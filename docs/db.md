as
erDiagram
    %% --- Entidades de Usuarios (Los 3 Niveles) ---
    Turistas {
        UUID turista_id PK
        VARCHAR nombre
        VARCHAR email UK
        VARCHAR password_hash
        BOOLEAN consentimiento_informado
        BOOLEAN esta_activo
        TIMESTAMP fecha_registro
    }
    
    Administradores {
        UUID admin_id PK
        VARCHAR nombre
        VARCHAR email UK
        VARCHAR password_hash
        ENUM role "('SUPER_ADMIN', 'ADMIN_LOCAL')"
        TIMESTAMP fecha_creacion
    }

    %% --- Entidades de Contenido Principal ---
    Rutas {
        UUID ruta_id PK
        VARCHAR nombre
        TEXT descripcion
        FLOAT distancia_km
        FLOAT duracion_horas
        ENUM dificultad "('FACIL', 'MODERADA', 'DIFICIL')"
        JSON perfil_elevacion_json
        GEOMETRY geofence_polygon
    }

    Servicios {
        UUID servicio_id PK
        UUID ruta_id FK
        VARCHAR nombre
        ENUM tipo_servicio "('EMERGENCIA', 'POLICIA', 'HOSPITAL', ...)"
        VARCHAR telefono
        VARCHAR enlace_web
        DECIMAL latitud
        DECIMAL longitud
    }

    %% --- Entidades de Reportes de Usuarios ---
    Alertas {
        UUID alerta_id PK
        UUID turista_id FK
        UUID ruta_id FK
        UUID admin_id_gestion FK
        ENUM tipo_alerta "('QUEJA', 'OBSTACULO', 'INCIDENTE', ...)"
        TEXT descripcion_texto
        DECIMAL latitud
        DECIMAL longitud
        ENUM estado_alerta "('NUEVA', 'EN_PROCESO', 'RESUELTA')"
        TIMESTAMP fecha_creacion
    }

    Experiencias {
        UUID experiencia_id PK
        UUID turista_id FK
        UUID ruta_id FK
        TEXT texto_experiencia
        INTEGER calificacion "1-5"
        DECIMAL latitud
        DECIMAL longitud
        TIMESTAMP fecha_creacion
    }

    Imagenes_Experiencia {
        UUID imagen_id PK
        UUID experiencia_id FK
        VARCHAR imagen_url
    }

    %% --- Entidad de Conectividad ---
    Registros_Conectividad {
        UUID registro_id PK
        UUID turista_id FK
        DECIMAL latitud
        DECIMAL longitud
        INTEGER fuerza_senal
        TIMESTAMP fecha_registro
    }

    %% --- Definición de Relaciones ---
    Turistas ||--o{ Alertas : "crea"
    Turistas ||--o{ Experiencias : "crea"
    Turistas }o--o{ Registros_Conectividad : "registra"
    
    Rutas ||--o{ Alertas : "contiene"
    Rutas ||--o{ Experiencias : "contiene"
    Rutas }o--|| Servicios : "tiene"

    Experiencias ||--o{ Imagenes_Experiencia : "tiene"

    Administradores }o--o{ Alertas : "gestiona" 
