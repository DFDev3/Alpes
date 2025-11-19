# Panel Administrativo - Entre los Alpes y los Andes

Panel de administración web para la plataforma de turismo y senderismo sostenible "Entre los Alpes y los Andes".

## 🎨 Características del Diseño

### Sistema de Diseño
- **Paleta de Colores:**
  - Primario: Verde Bosque (#166534) - Acciones principales y sidebar
  - Secundario: Tierra/Arcilla (#d97706) - Alertas y acentos
  - Fondo: Gris claro (#F3F4F6) - Fondo de aplicación
  - Tarjetas: Blanco (#FFFFFF) - Contenedores

### Componentes UI
- Componentes estilo shadcn/ui con TailwindCSS
- Diseño responsive (móvil, tablet, desktop)
- Skeletons para estados de carga
- Bordes redondeados y sombras sutiles

## 📱 Vistas Implementadas

### 1. Dashboard
- 4 KPI Cards (Turistas, Alertas Pendientes, Calificación, Rutas)
- Gráfico de área: Actividad de visitantes (últimos 6 meses)
- Gráfico circular: Distribución de alertas por tipo
- Widget de actividad reciente

### 2. Gestión de Rutas
- Tabla con filtros (búsqueda, dificultad)
- Modal de crear/editar con 4 tabs:
  - **General:** Nombres multiidioma, descripción, dificultad
  - **Multimedia:** Drag & drop para portada y galería
  - **Mapa y Servicios:** Geofence + puntos de interés
  - **Conectividad:** Upload de datos CSV/Excel

### 3. Bandeja de Alertas
- Diseño tipo "inbox" expandible
- Badges de estado: Nueva (Rojo), En Proceso (Amarillo), Resuelta (Verde)
- Filtros por tipo y estado
- Detalles: GPS, imágenes, acciones de gestión

### 4. Experiencias de Turistas
- Grid de cards con valoraciones
- Sistema de estrellas (1-5)
- Filtros por calificación
- Visualización de imágenes

### 5. Gestión de Usuarios (SuperAdmin)
- Tabla de administradores locales
- Modal de creación con checkboxes de permisos por ruta
- Asignación de múltiples rutas

### 6. Reportes
- Generador de informes PDF/Excel
- Selector de rango de fechas
- Historial de reportes generados

## 🚀 Instalación y Ejecución

### Prerequisitos
- Node.js v22+ 
- npm v10+

### Instalar Dependencias

```powershell
cd C:\Users\Unab\Desktop\Code\Alpes\web
npm install
```

### Ejecutar en Desarrollo

```powershell
npm start
```

La aplicación estará disponible en `http://localhost:3000`

### Build para Producción

```powershell
npm run build
```

## 🛠️ Stack Tecnológico

- **React 18.2** con TypeScript
- **TailwindCSS** - Estilos utility-first
- **Lucide React** - Iconos
- **Recharts** - Gráficos y visualizaciones
- **React Router DOM** - Navegación

## 📂 Estructura del Proyecto

```
web/src/
├── components/
│   ├── layout/
│   │   ├── AdminLayout.tsx    # Layout principal
│   │   └── Sidebar.tsx        # Sidebar con navegación
│   └── ui/                    # Componentes reutilizables
│       ├── badge.tsx
│       ├── button.tsx
│       ├── card.tsx
│       ├── dialog.tsx
│       ├── input.tsx
│       ├── select.tsx
│       ├── skeleton.tsx
│       ├── table.tsx
│       ├── tabs.tsx
│       └── textarea.tsx
├── lib/
│   └── utils.ts               # Utilidades (cn function)
├── pages/
│   ├── Dashboard.tsx          # Vista principal
│   ├── Rutas.tsx             # Gestión de rutas
│   ├── Alertas.tsx           # Bandeja de alertas
│   ├── Experiencias.tsx      # Valoraciones
│   ├── Usuarios.tsx          # Gestión de admins
│   └── Reportes.tsx          # Exportación
├── App.tsx                    # Router principal
└── index.tsx                  # Entry point
```

## 🎯 Roles de Usuario

### SuperAdmin
- Acceso completo a todas las vistas
- Puede crear/editar/eliminar rutas
- Gestiona administradores locales
- Asigna permisos de rutas

### Admin Local
- Dashboard (filtrado por rutas asignadas)
- Gestión de alertas de sus rutas
- Visualización de experiencias
- Generación de reportes

## 🔐 Autenticación (Pendiente)

Actualmente el rol de usuario está mockeado en `App.tsx`:

```typescript
const userRole: 'SUPER_ADMIN' | 'ADMIN_LOCAL' = 'SUPER_ADMIN';
```

Para integrar autenticación real:
1. Implementar contexto de autenticación
2. Conectar con API de backend (`/api/v1/auth/login`)
3. Guardar token JWT en localStorage/cookie
4. Proteger rutas según rol

## 📊 Datos Mock

Todas las vistas usan datos de ejemplo. Para conectar con el backend:

1. Crear servicio de API en `src/services/api.ts`
2. Usar axios para llamadas HTTP
3. Reemplazar datos mock con llamadas reales
4. Implementar manejo de errores y estados de carga

## 🎨 Personalización

### Colores
Editar `tailwind.config.js` para cambiar la paleta:

```javascript
colors: {
  primary: { 600: '#166534' },  // Verde bosque
  secondary: { 600: '#d97706' }, // Tierra
}
```

### Fuentes
Por defecto usa Inter/Roboto. Para cambiar, edita `tailwind.config.js`:

```javascript
fontFamily: {
  sans: ['TuFuente', 'system-ui'],
}
```

## 🐛 Solución de Problemas

### Error: Module not found
```powershell
npm install
```

### Estilos de Tailwind no se aplican
Verifica que `tailwind.config.js` y `postcss.config.js` estén en la raíz de `web/`

### Componentes no se importan
Verifica que `tsconfig.json` tenga configurado el alias `@/*`:

```json
"paths": {
  "@/*": ["src/*"]
}
```

## 📝 Próximos Pasos

- [ ] Integrar autenticación JWT
- [ ] Conectar con API REST del backend
- [ ] Implementar subida real de archivos
- [ ] Agregar integración de mapas (Leaflet/MapBox)
- [ ] Implementar websockets para alertas en tiempo real
- [ ] Agregar tests unitarios (Jest/React Testing Library)

## 👥 Desarrollado para

**Entre los Alpes y los Andes**  
Plataforma de turismo y senderismo sostenible  
Santander, Colombia

---

**Versión:** 1.0.0  
**Última actualización:** Noviembre 2025
