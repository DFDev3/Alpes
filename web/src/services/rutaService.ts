/**
 * API Service for Rutas (Routes)
 */
import axios from 'axios';

const API_BASE_URL = process.env.REACT_APP_API_BASE_URL || 'http://127.0.0.1:8000/api/v1';

export interface RutaFormData {
  orden?: number;
  nombre_i18n: {
    es: string;
    en: string;
    fr: string;
  };
  descripcion_i18n: {
    es: string;
    en: string;
    fr: string;
  };
  municipio_origen: string;
  municipio_destino: string;
  distancia_km: number;
  duracion_horas: number;
  dificultad_i18n: {
    es: string;
    en: string;
    fr: string;
  };
  kmz_file?: File;
  banner_image?: File;
  mapa_image?: File;
  elevacion_image?: File;
}

export interface ImagenRuta {
  imagen_url: string;
  orden: number;
}

/**
 * Create a new route with KMZ file upload
 */
export const createRuta = async (data: RutaFormData): Promise<any> => {
  const formData = new FormData();

  // Add JSON fields
  formData.append('nombre_i18n', JSON.stringify(data.nombre_i18n));
  formData.append('descripcion_i18n', JSON.stringify(data.descripcion_i18n));
  formData.append('dificultad_i18n', JSON.stringify(data.dificultad_i18n));
  formData.append('municipio_origen', data.municipio_origen);
  formData.append('municipio_destino', data.municipio_destino);
  formData.append('distancia_km', data.distancia_km.toString());
  formData.append('duracion_horas', data.duracion_horas.toString());

  if (data.orden !== undefined) {
    formData.append('orden', data.orden.toString());
  }

  // Add KMZ file if provided
  if (data.kmz_file) {
    formData.append('kmz_file', data.kmz_file);
  }

  // Add image files if provided (backend will rename them automatically)
  if (data.banner_image) {
    formData.append('banner_image', data.banner_image);
  }
  if (data.mapa_image) {
    formData.append('mapa_image', data.mapa_image);
  }
  if (data.elevacion_image) {
    formData.append('elevacion_image', data.elevacion_image);
  }

  const response = await axios.post(`${API_BASE_URL}/admin/rutas/`, formData, {
    headers: {
      'Content-Type': 'multipart/form-data',
      // TODO: Add authentication token
      // 'Authorization': `Bearer ${getAuthToken()}`
    },
  });

  return response.data;
};

/**
 * Update an existing route
 */
export const updateRuta = async (rutaId: string, data: RutaFormData): Promise<any> => {
  const formData = new FormData();

  formData.append('nombre_i18n', JSON.stringify(data.nombre_i18n));
  formData.append('municipio_origen', data.municipio_origen);
  formData.append('municipio_destino', data.municipio_destino);
  formData.append('descripcion_i18n', JSON.stringify(data.descripcion_i18n));
  formData.append('dificultad_i18n', JSON.stringify(data.dificultad_i18n));
  formData.append('distancia_km', data.distancia_km.toString());
  formData.append('duracion_horas', data.duracion_horas.toString());

  if (data.orden !== undefined) {
    formData.append('orden', data.orden.toString());
  }

  if (data.kmz_file) {
    formData.append('kmz_file', data.kmz_file);
  }

  // Add image files if provided (backend will rename them automatically)
  if (data.banner_image) {
    formData.append('banner_image', data.banner_image);
  }
  if (data.mapa_image) {
    formData.append('mapa_image', data.mapa_image);
  }
  if (data.elevacion_image) {
    formData.append('elevacion_image', data.elevacion_image);
  }

  const response = await axios.put(`${API_BASE_URL}/admin/rutas/${rutaId}/`, formData, {
    headers: {
      'Content-Type': 'multipart/form-data',
    },
  });

  return response.data;
};

/**
 * Get all routes (public endpoint)
 */
export const getRutas = async (): Promise<any[]> => {
  const response = await axios.get(`${API_BASE_URL}/rutas/`);
  return response.data;
};

/**
 * Get route details
 */
export const getRutaDetail = async (rutaId: string): Promise<any> => {
  const response = await axios.get(`${API_BASE_URL}/rutas/${rutaId}/`);
  return response.data;
};

/**
 * Delete a route (SUPER_ADMIN only)
 */
export const deleteRuta = async (rutaId: string): Promise<void> => {
  await axios.delete(`${API_BASE_URL}/admin/rutas/${rutaId}/`);
};

/**
 * Get municipios with statistics from routes
 */
export interface MunicipioData {
  nombre: string;
  rutasOrigen: number;
  rutasDestino: number;
  totalRutas: number;
  distanciaTotal: number;
}

export const getMunicipiosFromRutas = async (): Promise<MunicipioData[]> => {
  const rutas = await getRutas();
  
  // Extract unique municipios
  const municipiosMap = new Map<string, MunicipioData>();
  
  rutas.forEach((ruta: any) => {
    const origen = ruta.municipio_origen;
    const destino = ruta.municipio_destino;
    
    // Process origin municipio
    if (origen) {
      if (!municipiosMap.has(origen)) {
        municipiosMap.set(origen, {
          nombre: origen,
          rutasOrigen: 0,
          rutasDestino: 0,
          totalRutas: 0,
          distanciaTotal: 0,
        });
      }
      const municipio = municipiosMap.get(origen)!;
      municipio.rutasOrigen += 1;
      municipio.totalRutas += 1;
      municipio.distanciaTotal += ruta.distancia_km || 0;
    }
    
    // Process destination municipio
    if (destino) {
      if (!municipiosMap.has(destino)) {
        municipiosMap.set(destino, {
          nombre: destino,
          rutasOrigen: 0,
          rutasDestino: 0,
          totalRutas: 0,
          distanciaTotal: 0,
        });
      }
      const municipio = municipiosMap.get(destino)!;
      municipio.rutasDestino += 1;
      municipio.totalRutas += 1;
      municipio.distanciaTotal += ruta.distancia_km || 0;
    }
  });
  
  return Array.from(municipiosMap.values()).sort((a, b) => 
    a.nombre.localeCompare(b.nombre)
  );
};
