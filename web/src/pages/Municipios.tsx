import React, { useState, useEffect } from 'react';
import { 
  MapPin, 
  Route as RouteIcon,
  ArrowRight,
  BarChart3,
  Map as MapIcon,
  Loader2
} from 'lucide-react';
import { 
  Card, 
  CardContent, 
  CardDescription,
  CardHeader, 
  CardTitle 
} from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { 
  Table, 
  TableBody, 
  TableCell, 
  TableHead, 
  TableHeader, 
  TableRow 
} from '@/components/ui/table';
import { getRutas } from '@/services/rutaService';

interface Ruta {
  ruta_id: string;
  nombre_i18n: {
    es: string;
    en: string;
    fr: string;
  };
  municipio_origen: string;
  municipio_destino: string;
  dificultad_i18n: {
    es: string;
    en: string;
    fr: string;
  };
  distancia_km: number;
  duracion_horas: number;
  imagen_portada_url?: string;
}


interface MunicipioStats {
  nombre: string;
  rutasOrigen: number;
  rutasDestino: number;
  totalRutas: number;
  distanciaTotal: number;
}

const getDificultadColor = (dificultad: string) => {
  const dificultadLower = dificultad.toLowerCase();
  if (dificultadLower.includes('fácil') || dificultadLower.includes('facil')) {
    return 'bg-green-100 text-green-800';
  }
  if (dificultadLower.includes('moderada') || dificultadLower.includes('moderate')) {
    return 'bg-orange-100 text-orange-800';
  }
  if (dificultadLower.includes('difícil') || dificultadLower.includes('dificil') || dificultadLower.includes('difficult')) {
    return 'bg-red-100 text-red-800';
  }
  return 'bg-slate-100 text-slate-800';
};

export const Municipios: React.FC = () => {
  const [selectedMunicipio, setSelectedMunicipio] = useState<string | null>(null);
  const [municipios, setMunicipios] = useState<MunicipioStats[]>([]);
  const [rutas, setRutas] = useState<Ruta[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // Fetch rutas and calculate municipios data
  useEffect(() => {
    const fetchData = async () => {
      try {
        setLoading(true);
        const rutasData = await getRutas();
        setRutas(rutasData);

        // Calculate municipios statistics
        const municipiosMap: Map<string, MunicipioStats> = new Map();
        
        rutasData.forEach((ruta: Ruta) => {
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
        
        const municipiosList = Array.from(municipiosMap.values()).sort((a: MunicipioStats, b: MunicipioStats) => 
          a.nombre.localeCompare(b.nombre)
        );
        
        setMunicipios(municipiosList);
        setError(null);
      } catch (err) {
        console.error('Error fetching data:', err);
        setError('Error al cargar los datos. Por favor, intenta de nuevo.');
      } finally {
        setLoading(false);
      }
    };

    fetchData();
  }, []);

  const municipioStats = selectedMunicipio 
    ? municipios.find(m => m.nombre === selectedMunicipio) || null 
    : null;
    
  const rutasRelacionadas = selectedMunicipio
    ? rutas.filter(r => r.municipio_origen === selectedMunicipio || r.municipio_destino === selectedMunicipio)
    : [];

  if (loading) {
    return (
      <div className="flex items-center justify-center h-96">
        <div className="text-center">
          <Loader2 className="w-12 h-12 mx-auto text-primary-600 animate-spin mb-4" />
          <p className="text-slate-500">Cargando municipios...</p>
        </div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="flex items-center justify-center h-96">
        <div className="text-center">
          <p className="text-red-500 mb-2">{error}</p>
          <button 
            onClick={() => window.location.reload()} 
            className="text-primary-600 hover:underline"
          >
            Reintentar
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-slate-900">Municipios</h1>
        <p className="text-slate-500 mt-1">
          Información y estadísticas por municipio
        </p>
      </div>

      {/* Grid Layout */}
      <div className="grid gap-6 lg:grid-cols-3">
        {/* Left Panel - Municipios List */}
        <Card className="lg:col-span-1">
          <CardHeader>
            <CardTitle>Municipios</CardTitle>
            <CardDescription>
              Selecciona un municipio para ver detalles
            </CardDescription>
          </CardHeader>
          <CardContent>
            <div className="space-y-2 max-h-[600px] overflow-y-auto">
              {municipios.map((municipio) => {
                const isSelected = selectedMunicipio === municipio.nombre;
                
                return (
                  <button
                    key={municipio.nombre}
                    onClick={() => setSelectedMunicipio(municipio.nombre)}
                    className={`w-full text-left p-3 rounded-lg border transition-all ${
                      isSelected
                        ? 'border-primary-600 bg-primary-50'
                        : 'border-slate-200 hover:border-slate-300 hover:bg-slate-50'
                    }`}
                  >
                    <div className="flex items-center justify-between mb-1">
                      <div className="flex items-center space-x-2">
                        <MapPin className={`w-4 h-4 ${isSelected ? 'text-primary-600' : 'text-slate-400'}`} />
                        <span className={`font-medium ${isSelected ? 'text-primary-900' : 'text-slate-900'}`}>
                          {municipio.nombre}
                        </span>
                      </div>
                      <Badge variant={municipio.totalRutas > 0 ? 'success' : 'secondary'}>
                        {municipio.totalRutas}
                      </Badge>
                    </div>
                    <p className="text-xs text-slate-500 ml-6">
                      {municipio.distanciaTotal.toFixed(1)} km total
                    </p>
                  </button>
                );
              })}
            </div>
          </CardContent>
        </Card>

        {/* Right Panel - Details */}
        <div className="lg:col-span-2 space-y-6">
          {!selectedMunicipio ? (
            <Card>
              <CardContent className="pt-6">
                <div className="text-center py-12">
                  <MapIcon className="w-16 h-16 mx-auto text-slate-300 mb-4" />
                  <h3 className="text-lg font-medium text-slate-900 mb-2">
                    Selecciona un Municipio
                  </h3>
                  <p className="text-sm text-slate-500">
                    Elige un municipio de la lista para ver sus estadísticas y rutas relacionadas
                  </p>
                </div>
              </CardContent>
            </Card>
          ) : (
            <>
              {/* Stats Cards */}
              <div className="grid gap-4 md:grid-cols-2">
                <Card>
                  <CardContent className="pt-6">
                    <div className="flex items-center justify-between">
                      <div>
                        <p className="text-sm font-medium text-slate-600">Rutas de Origen</p>
                        <p className="text-3xl font-bold text-slate-900 mt-1">
                          {municipioStats?.rutasOrigen || 0}
                        </p>
                      </div>
                      <div className="w-12 h-12 bg-green-100 rounded-full flex items-center justify-center">
                        <ArrowRight className="w-6 h-6 text-green-600" />
                      </div>
                    </div>
                    <p className="text-xs text-slate-500 mt-2">
                      Rutas que inician en {selectedMunicipio}
                    </p>
                  </CardContent>
                </Card>

                <Card>
                  <CardContent className="pt-6">
                    <div className="flex items-center justify-between">
                      <div>
                        <p className="text-sm font-medium text-slate-600">Rutas de Destino</p>
                        <p className="text-3xl font-bold text-slate-900 mt-1">
                          {municipioStats?.rutasDestino || 0}
                        </p>
                      </div>
                      <div className="w-12 h-12 bg-blue-100 rounded-full flex items-center justify-center">
                        <MapPin className="w-6 h-6 text-blue-600" />
                      </div>
                    </div>
                    <p className="text-xs text-slate-500 mt-2">
                      Rutas que terminan en {selectedMunicipio}
                    </p>
                  </CardContent>
                </Card>

                <Card>
                  <CardContent className="pt-6">
                    <div className="flex items-center justify-between">
                      <div>
                        <p className="text-sm font-medium text-slate-600">Total Rutas</p>
                        <p className="text-3xl font-bold text-slate-900 mt-1">
                          {municipioStats?.totalRutas || 0}
                        </p>
                      </div>
                      <div className="w-12 h-12 bg-primary-100 rounded-full flex items-center justify-center">
                        <RouteIcon className="w-6 h-6 text-primary-600" />
                      </div>
                    </div>
                    <p className="text-xs text-slate-500 mt-2">
                      Rutas conectadas al municipio
                    </p>
                  </CardContent>
                </Card>

                <Card>
                  <CardContent className="pt-6">
                    <div className="flex items-center justify-between">
                      <div>
                        <p className="text-sm font-medium text-slate-600">Distancia Total</p>
                        <p className="text-3xl font-bold text-slate-900 mt-1">
                          {municipioStats?.distanciaTotal.toFixed(1)} km
                        </p>
                      </div>
                      <div className="w-12 h-12 bg-secondary-100 rounded-full flex items-center justify-center">
                        <BarChart3 className="w-6 h-6 text-secondary-600" />
                      </div>
                    </div>
                    <p className="text-xs text-slate-500 mt-2">
                      Suma de todas las rutas relacionadas
                    </p>
                  </CardContent>
                </Card>
              </div>

              {/* Routes Table */}
              <Card>
                <CardHeader>
                  <CardTitle>Rutas Relacionadas</CardTitle>
                  <CardDescription>
                    Todas las rutas que inician o terminan en {selectedMunicipio}
                  </CardDescription>
                </CardHeader>
                <CardContent>
                  {rutasRelacionadas.length === 0 ? (
                    <div className="text-center py-8">
                      <RouteIcon className="w-12 h-12 mx-auto text-slate-300 mb-3" />
                      <p className="text-sm text-slate-500">
                        No hay rutas relacionadas con este municipio
                      </p>
                    </div>
                  ) : (
                    <Table>
                      <TableHeader>
                        <TableRow>
                          <TableHead>Ruta</TableHead>
                          <TableHead>Dificultad</TableHead>
                          <TableHead>Distancia</TableHead>
                          <TableHead>Duración</TableHead>
                          <TableHead>Tipo</TableHead>
                        </TableRow>
                      </TableHeader>
                      <TableBody>
                        {rutasRelacionadas.map((ruta) => (
                          <TableRow key={ruta.ruta_id}>
                            <TableCell>
                              <div className="flex items-center space-x-2">
                                <span className="font-medium text-slate-900">
                                  {ruta.municipio_origen}
                                </span>
                                <ArrowRight className="w-4 h-4 text-slate-400" />
                                <span className="font-medium text-slate-900">
                                  {ruta.municipio_destino}
                                </span>
                              </div>
                            </TableCell>
                            <TableCell>
                              <Badge className={getDificultadColor(ruta.dificultad_i18n.es)}>
                                {ruta.dificultad_i18n.es}
                              </Badge>
                            </TableCell>
                            <TableCell>{ruta.distancia_km} km</TableCell>
                            <TableCell>{ruta.duracion_horas} hrs</TableCell>
                            <TableCell>
                              {ruta.municipio_origen === selectedMunicipio ? (
                                <Badge variant="success">Origen</Badge>
                              ) : (
                                <Badge variant="default">Destino</Badge>
                              )}
                            </TableCell>
                          </TableRow>
                        ))}
                      </TableBody>
                    </Table>
                  )}
                </CardContent>
              </Card>
            </>
          )}
        </div>
      </div>
    </div>
  );
};

export default Municipios;
