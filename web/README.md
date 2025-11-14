# Alpes Andes Web - React Frontend

Frontend de la aplicación Alpes Andes construido con React.

## 🚀 Tecnologías

- React 18
- React Router v6
- Axios
- CSS3

## 📦 Instalación

### Con Docker (Recomendado)
```bash
# Desde la raíz del proyecto
make dev
```

### Local
```bash
cd web
npm install
npm start
```

## 🔧 Scripts Disponibles

- `npm start` - Inicia servidor de desarrollo
- `npm build` - Construye para producción
- `npm test` - Ejecuta tests
- `npm run lint` - Ejecuta linter
- `npm run format` - Formatea código

## 🌐 URLs

- Desarrollo: http://localhost:3000
- API Backend: http://localhost:8000/api/v1

## 📁 Estructura

```
web/
├── public/          # Archivos estáticos
├── src/
│   ├── components/  # Componentes React
│   ├── pages/       # Páginas
│   ├── services/    # Servicios API
│   ├── utils/       # Utilidades
│   ├── App.js       # Componente principal
│   └── index.js     # Punto de entrada
└── package.json
```

## 🔐 Variables de Entorno

Copia `.env.example` a `.env` y configura:

```bash
REACT_APP_API_URL=http://localhost:8000/api/v1
```

## 🚀 Deployment

Ver archivo `Dockerfile` para construcción de producción con Nginx.
