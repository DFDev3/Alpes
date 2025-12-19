import React, { useState } from 'react';
import { 
  MapPin, 
  TrendingUp, 
  Route as RouteIcon,
  ArrowRight,
  BarChart3,
  Map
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

// Mock data - en producción vendría del backend
const municipios = [
  'Zapatoca',
  'La Fuente',
  'Guane',
  'Barichara',
  'Villanueva',
  'Jordán',
  'Los Santos',
  'Aratoca',
  'San Miguel',
  'Laguna',
  'Molagavita',
  'Cepitá',
  'El Pescadero',
  'La Mesa',
];

const mockRutas = [
  {
    id: 'r1',
    nombre: 'Zapatoca - La Fuente',
    origen: 'Zapatoca',
    destino: 'La Fuente',
    dificultad: 'MODERADA',
    distancia: 20.0,
    duracion: 6.5,
    estado: 'Activa',
  },
  {
    id: 'r2',
    nombre: 'La Fuente - Guane',
    origen: 'La Fuente',
    destino: 'Guane',
    dificultad: 'MODERADA',
    distancia: 13.8,
    duracion: 5.0,
    estado: 'Activa',
  },
  {
    id: 'r3',
    nombre: 'Guane - Barichara',
    origen: 'Guane',
    destino: 'Barichara',
    dificultad: 'FACIL',
    distancia: 5.4,
    duracion: 2.0,
    estado: 'Activa',
  },
  {
    id: 'r4',
    nombre: 'Barichara - Villanueva',
    origen: 'Barichara',
    destino: 'Villanueva',
    dificultad: 'MODERADA',
    distancia: 18.2,
    duracion: 5.5,
    estado: 'Activa',
  },
  {
    id: 'r5',
    nombre: 'Villanueva - Jordán',
    origen: 'Villanueva',
    destino: 'Jordán',
    dificultad: 'DIFICIL',
    distancia: 15.6,
    duracion: 6.0,
    estado: 'Activa',
  },
];

interface MunicipioStats {
  nombre: string;
  rutasOrigen: number;
  rutasDestino: number;
  totalRutas: number;
  distanciaTotal: number;
  dificultadPromedio: string;
}

const getMunicipioStats = (municipio: string): MunicipioStats => {
  const rutasOrigen = mockRutas.filter(r => r.origen === municipio);
  const rutasDestino = mockRutas.filter(r => r.destino === municipio);
  const totalRutas = rutasOrigen.length + rutasDestino.length;
  const distanciaTotal = [...rutasOrigen, ...rutasDestino].reduce((sum, r) => sum + r.distancia, 0);

  return {
    nombre: municipio,
    rutasOrigen: rutasOrigen.length,
    rutasDestino: rutasDestino.length,
    totalRutas,
    distanciaTotal,
    dificultadPromedio: 'Moderada',
  };
};

const getDificultadColor = (dificultad: string) => {
  switch (dificultad) {
    case 'FACIL':
      return 'bg-green-100 text-green-800';
    case 'MODERADA':
      return 'bg-orange-100 text-orange-800';
    case 'DIFICIL':
      return 'bg-red-100 text-red-800';
    default:
      return 'bg-slate-100 text-slate-800';
  }
};

export const Municipios: React.FC = () => {
  const [selectedMunicipio, setSelectedMunicipio] = useState<string | null>(null);

  const municipioStats = selectedMunicipio ? getMunicipioStats(selectedMunicipio) : null;
  const rutasRelacionadas = selectedMunicipio
    ? mockRutas.filter(r => r.origen === selectedMunicipio || r.destino === selectedMunicipio)
    : [];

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
                const stats = getMunicipioStats(municipio);
                const isSelected = selectedMunicipio === municipio;
                
                return (
                  <button
                    key={municipio}
                    onClick={() => setSelectedMunicipio(municipio)}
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
                          {municipio}
                        </span>
                      </div>
                      <Badge variant={stats.totalRutas > 0 ? 'success' : 'secondary'}>
                        {stats.totalRutas}
                      </Badge>
                    </div>
                    <p className="text-xs text-slate-500 ml-6">
                      {stats.distanciaTotal.toFixed(1)} km total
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
                  <Map className="w-16 h-16 mx-auto text-slate-300 mb-4" />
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
                          <TableRow key={ruta.id}>
                            <TableCell>
                              <div className="flex items-center space-x-2">
                                <span className="font-medium text-slate-900">
                                  {ruta.origen}
                                </span>
                                <ArrowRight className="w-4 h-4 text-slate-400" />
                                <span className="font-medium text-slate-900">
                                  {ruta.destino}
                                </span>
                              </div>
                            </TableCell>
                            <TableCell>
                              <Badge className={getDificultadColor(ruta.dificultad)}>
                                {ruta.dificultad === 'FACIL' ? 'Fácil' : 
                                 ruta.dificultad === 'MODERADA' ? 'Moderada' : 'Difícil'}
                              </Badge>
                            </TableCell>
                            <TableCell>{ruta.distancia} km</TableCell>
                            <TableCell>{ruta.duracion} hrs</TableCell>
                            <TableCell>
                              {ruta.origen === selectedMunicipio ? (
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
