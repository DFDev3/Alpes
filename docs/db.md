as
erDiagram
    %% --- 1. USUARIOS Y PERMISOS ---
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

    Admin_Rutas_Permisos {
        UUID permiso_id PK
        UUID admin_id FK
        UUID ruta_id FK
        TIMESTAMP fecha_asignacion
    }

    %% --- 2. CONTENIDO OFICIAL (RUTAS Y SERVICIOS) ---
    Rutas {
        UUID ruta_id PK
        JSON nombre_i18n "{es, en, fr}"
        JSON descripcion_i18n "{es, en, fr}"
        FLOAT distancia_km
        FLOAT duracion_horas
        ENUM dificultad "('FACIL', 'MODERADA', 'DIFICIL')"
        GEOMETRY geofence_polygon "Para detectar si esta en ruta"
        TIMESTAMP fecha_creacion
        TIMESTAMP fecha_actualizacion
    }

    Imagenes_Ruta {
        UUID imagen_id PK
        UUID ruta_id FK
        VARCHAR imagen_url
        INTEGER orden "Para controlar que foto sale primero"
    }

    Servicios {
        UUID servicio_id PK
        UUID ruta_id FK
        JSON nombre_i18n "{es, en, fr}"
        ENUM tipo_servicio "('POLICIA', 'HOSPITAL', 'BOMBEROS', 'RESTAURANTE', 'HOTEL')"
        VARCHAR telefono "Usado para Botón de Pánico"
        VARCHAR enlace_web
        DECIMAL latitud
        DECIMAL longitud
    }

    Datos_Conectividad_Oficial {
        UUID dato_id PK
        UUID ruta_id FK
        DECIMAL latitud
        DECIMAL longitud
        ENUM operador "('CLARO', 'MOVISTAR', 'TIGO', 'WOM')"
        INTEGER nivel_senal "1-5 o dBm"
        ENUM tecnologia "('3G', '4G', '5G')"
    }

    %% --- 3. REPORTES DE USUARIOS (OFFLINE FIRST) ---
    Alertas {
        UUID alerta_id PK
        UUID turista_id FK
        UUID ruta_id FK
        ENUM tipo_alerta "('QUEJA', 'OBSTACULO', 'INCIDENTE', 'NOTICIA', 'FELICITACION')"
        TEXT descripcion_texto
        DECIMAL latitud
        DECIMAL longitud
        ENUM estado_alerta "('NUEVA', 'EN_PROCESO', 'RESUELTA')"
        TIMESTAMP fecha_creacion
    }

    Imagenes_Alerta {
        UUID imagen_id PK
        UUID alerta_id FK
        VARCHAR imagen_url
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

    %% --- RELACIONES ---
    %% Gestión de permisos
    Administradores ||--o{ Admin_Rutas_Permisos : "tiene"
    Rutas ||--o{ Admin_Rutas_Permisos : "es_gestionada_por"

    %% Contenido de Rutas
    Rutas ||--o{ Servicios : "tiene_puntos_de_interes"
    Rutas ||--o{ Imagenes_Ruta : "tiene_galeria"
    Rutas ||--o{ Datos_Conectividad_Oficial : "tiene_mapa_calor"

    %% Interacción de Usuarios
    Turistas ||--o{ Alertas : "reporta"
    Turistas ||--o{ Experiencias : "comparte"
    
    %% Relación de reportes con rutas
    Rutas ||--o{ Alertas : "registra_incidentes_en"
    Rutas ||--o{ Experiencias : "registra_vivencias_en"
    
    %% Imágenes de reportes
    Alertas ||--o{ Imagenes_Alerta : "contiene"
    Experiencias ||--o{ Imagenes_Experiencia : "contiene"