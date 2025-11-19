import React, { useState } from 'react';
import { 
  AlertTriangle, 
  MessageSquare, 
  Filter,
  MapPin,
  Clock,
  User,
  ChevronDown,
  ChevronUp,
  CheckCircle,
  XCircle
} from 'lucide-react';
import { 
  Card, 
  CardContent, 
  CardHeader, 
  CardTitle 
} from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Select } from '@/components/ui/select';
import { cn } from '@/lib/utils';

// Mock data
const mockAlertas = [
  {
    id: 'a1',
    tipo: 'OBSTACULO',
    ruta: 'Ruta de los Santos',
    turista: 'Juan Pérez',
    descripcion: 'Hay un árbol caído bloqueando el camino principal. Es necesario tomar una ruta alterna o remover el obstáculo.',
    latitud: 7.12345,
    longitud: -73.45678,
    estado: 'NUEVA',
    fecha: '2025-11-19T08:30:00Z',
    imagenes: ['https://via.placeholder.com/400x300'],
  },
  {
    id: 'a2',
    tipo: 'QUEJA',
    ruta: 'Camino Real',
    turista: 'María González',
    descripcion: 'La señalización en el kilómetro 5 está muy deteriorada y poco visible.',
    latitud: 7.23456,
    longitud: -73.56789,
    estado: 'EN_PROCESO',
    fecha: '2025-11-18T14:15:00Z',
    imagenes: [],
  },
  {
    id: 'a3',
    tipo: 'INCIDENTE',
    ruta: 'Sendero El Bosque',
    turista: 'Carlos Rodríguez',
    descripcion: 'Se observó actividad de animales salvajes cerca del área de camping.',
    latitud: 7.34567,
    longitud: -73.67890,
    estado: 'RESUELTA',
    fecha: '2025-11-17T10:00:00Z',
    imagenes: [],
  },
  {
    id: 'a4',
    tipo: 'NOTICIA',
    ruta: 'Ruta de los Santos',
    turista: 'Ana Martínez',
    descripcion: 'Nuevos carteles informativos instalados en los puntos de descanso.',
    latitud: 7.45678,
    longitud: -73.78901,
    estado: 'NUEVA',
    fecha: '2025-11-19T09:45:00Z',
    imagenes: [],
  },
];

const getAlertIcon = (tipo: string) => {
  switch (tipo) {
    case 'OBSTACULO':
      return <AlertTriangle className="w-5 h-5" />;
    case 'QUEJA':
      return <MessageSquare className="w-5 h-5" />;
    case 'INCIDENTE':
      return <XCircle className="w-5 h-5" />;
    case 'NOTICIA':
      return <CheckCircle className="w-5 h-5" />;
    default:
      return <AlertTriangle className="w-5 h-5" />;
  }
};

const getAlertColor = (tipo: string) => {
  switch (tipo) {
    case 'OBSTACULO':
      return 'text-secondary-600 bg-secondary-100';
    case 'QUEJA':
      return 'text-red-600 bg-red-100';
    case 'INCIDENTE':
      return 'text-orange-600 bg-orange-100';
    case 'NOTICIA':
      return 'text-blue-600 bg-blue-100';
    default:
      return 'text-slate-600 bg-slate-100';
  }
};

const getEstadoBadge = (estado: string) => {
  switch (estado) {
    case 'NUEVA':
      return <Badge variant="danger">Nueva</Badge>;
    case 'EN_PROCESO':
      return <Badge variant="warning">En Proceso</Badge>;
    case 'RESUELTA':
      return <Badge variant="success">Resuelta</Badge>;
    default:
      return <Badge>{estado}</Badge>;
  }
};

const formatDate = (dateString: string) => {
  const date = new Date(dateString);
  const now = new Date();
  const diffMs = now.getTime() - date.getTime();
  const diffMins = Math.floor(diffMs / 60000);
  const diffHours = Math.floor(diffMs / 3600000);
  const diffDays = Math.floor(diffMs / 86400000);

  if (diffMins < 60) return `Hace ${diffMins} minuto${diffMins !== 1 ? 's' : ''}`;
  if (diffHours < 24) return `Hace ${diffHours} hora${diffHours !== 1 ? 's' : ''}`;
  if (diffDays < 7) return `Hace ${diffDays} día${diffDays !== 1 ? 's' : ''}`;
  
  return date.toLocaleDateString('es-ES', { 
    day: 'numeric', 
    month: 'short', 
    year: 'numeric' 
  });
};

interface AlertaItemProps {
  alerta: typeof mockAlertas[0];
  onEstadoChange: (id: string, nuevoEstado: string) => void;
}

const AlertaItem: React.FC<AlertaItemProps> = ({ alerta, onEstadoChange }) => {
  const [expanded, setExpanded] = useState(false);

  return (
    <div className="border border-slate-200 rounded-xl overflow-hidden hover:shadow-md transition-shadow">
      {/* Header - Always visible */}
      <div 
        className="p-4 cursor-pointer hover:bg-slate-50 transition-colors"
        onClick={() => setExpanded(!expanded)}
      >
        <div className="flex items-start space-x-4">
          {/* Icon */}
          <div className={cn(
            "w-10 h-10 rounded-full flex items-center justify-center flex-shrink-0",
            getAlertColor(alerta.tipo)
          )}>
            {getAlertIcon(alerta.tipo)}
          </div>

          {/* Content */}
          <div className="flex-1 min-w-0">
            <div className="flex items-start justify-between mb-2">
              <div className="flex items-center space-x-2">
                <h3 className="text-sm font-semibold text-slate-900">
                  {alerta.ruta}
                </h3>
                <Badge variant="outline" className="text-xs">
                  {alerta.tipo}
                </Badge>
              </div>
              {getEstadoBadge(alerta.estado)}
            </div>

            <p className="text-sm text-slate-600 line-clamp-2 mb-2">
              {alerta.descripcion}
            </p>

            <div className="flex items-center space-x-4 text-xs text-slate-500">
              <span className="flex items-center">
                <User className="w-3 h-3 mr-1" />
                {alerta.turista}
              </span>
              <span className="flex items-center">
                <Clock className="w-3 h-3 mr-1" />
                {formatDate(alerta.fecha)}
              </span>
            </div>
          </div>

          {/* Expand Icon */}
          <button className="flex-shrink-0 p-1">
            {expanded ? (
              <ChevronUp className="w-5 h-5 text-slate-400" />
            ) : (
              <ChevronDown className="w-5 h-5 text-slate-400" />
            )}
          </button>
        </div>
      </div>

      {/* Expanded Details */}
      {expanded && (
        <div className="border-t border-slate-200 bg-slate-50 p-4 space-y-4">
          {/* Full Description */}
          <div>
            <h4 className="text-sm font-medium text-slate-900 mb-2">
              Descripción Completa
            </h4>
            <p className="text-sm text-slate-600">
              {alerta.descripcion}
            </p>
          </div>

          {/* Location */}
          <div>
            <h4 className="text-sm font-medium text-slate-900 mb-2 flex items-center">
              <MapPin className="w-4 h-4 mr-1" />
              Ubicación GPS
            </h4>
            <p className="text-sm text-slate-600 font-mono">
              Lat: {alerta.latitud.toFixed(5)}, Lng: {alerta.longitud.toFixed(5)}
            </p>
          </div>

          {/* Images */}
          {alerta.imagenes.length > 0 && (
            <div>
              <h4 className="text-sm font-medium text-slate-900 mb-2">
                Imágenes Adjuntas
              </h4>
              <div className="grid grid-cols-2 md:grid-cols-3 gap-2">
                {alerta.imagenes.map((img, i) => (
                  <img
                    key={i}
                    src={img}
                    alt={`Imagen ${i + 1}`}
                    className="w-full h-32 object-cover rounded-lg"
                  />
                ))}
              </div>
            </div>
          )}

          {/* Actions */}
          <div className="flex items-center justify-between pt-2 border-t border-slate-200">
            <div className="space-x-2">
              <Button
                size="sm"
                variant="outline"
                onClick={() => onEstadoChange(alerta.id, 'EN_PROCESO')}
                disabled={alerta.estado === 'EN_PROCESO'}
              >
                Marcar En Proceso
              </Button>
              <Button
                size="sm"
                className="bg-green-600 hover:bg-green-700 text-white"
                onClick={() => onEstadoChange(alerta.id, 'RESUELTA')}
                disabled={alerta.estado === 'RESUELTA'}
              >
                <CheckCircle className="w-4 h-4 mr-1" />
                Marcar Resuelta
              </Button>
            </div>
            <Button
              size="sm"
              variant="ghost"
              className="text-red-600 hover:text-red-700"
            >
              Eliminar
            </Button>
          </div>
        </div>
      )}
    </div>
  );
};

export const Alertas: React.FC = () => {
  const [tipoFilter, setTipoFilter] = useState('');
  const [estadoFilter, setEstadoFilter] = useState('');
  const [alertas, setAlertas] = useState(mockAlertas);

  const handleEstadoChange = (id: string, nuevoEstado: string) => {
    setAlertas(alertas.map(a => 
      a.id === id ? { ...a, estado: nuevoEstado } : a
    ));
  };

  const filteredAlertas = alertas.filter(alerta => {
    const matchesTipo = !tipoFilter || alerta.tipo === tipoFilter;
    const matchesEstado = !estadoFilter || alerta.estado === estadoFilter;
    return matchesTipo && matchesEstado;
  });

  const stats = {
    nuevas: alertas.filter(a => a.estado === 'NUEVA').length,
    enProceso: alertas.filter(a => a.estado === 'EN_PROCESO').length,
    resueltas: alertas.filter(a => a.estado === 'RESUELTA').length,
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-slate-900">Bandeja de Alertas</h1>
        <p className="text-slate-500 mt-1">
          Gestiona los reportes e incidentes de las rutas
        </p>
      </div>

      {/* Stats */}
      <div className="grid gap-4 md:grid-cols-3">
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-slate-600">Nuevas</p>
                <p className="text-3xl font-bold text-red-600">{stats.nuevas}</p>
              </div>
              <div className="w-12 h-12 bg-red-100 rounded-full flex items-center justify-center">
                <AlertTriangle className="w-6 h-6 text-red-600" />
              </div>
            </div>
          </CardContent>
        </Card>
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-slate-600">En Proceso</p>
                <p className="text-3xl font-bold text-yellow-600">{stats.enProceso}</p>
              </div>
              <div className="w-12 h-12 bg-yellow-100 rounded-full flex items-center justify-center">
                <Clock className="w-6 h-6 text-yellow-600" />
              </div>
            </div>
          </CardContent>
        </Card>
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-slate-600">Resueltas</p>
                <p className="text-3xl font-bold text-green-600">{stats.resueltas}</p>
              </div>
              <div className="w-12 h-12 bg-green-100 rounded-full flex items-center justify-center">
                <CheckCircle className="w-6 h-6 text-green-600" />
              </div>
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Filters */}
      <Card>
        <CardContent className="pt-6">
          <div className="flex flex-col sm:flex-row gap-4">
            <div className="flex-1 flex items-center space-x-2">
              <Filter className="w-4 h-4 text-slate-400" />
              <Select 
                value={tipoFilter}
                onChange={(e) => setTipoFilter(e.target.value)}
                className="flex-1"
              >
                <option value="">Todos los tipos</option>
                <option value="OBSTACULO">Obstáculos</option>
                <option value="QUEJA">Quejas</option>
                <option value="INCIDENTE">Incidentes</option>
                <option value="NOTICIA">Noticias</option>
              </Select>
            </div>
            <Select 
              value={estadoFilter}
              onChange={(e) => setEstadoFilter(e.target.value)}
              className="w-full sm:w-48"
            >
              <option value="">Todos los estados</option>
              <option value="NUEVA">Nuevas</option>
              <option value="EN_PROCESO">En Proceso</option>
              <option value="RESUELTA">Resueltas</option>
            </Select>
          </div>
        </CardContent>
      </Card>

      {/* Alertas List */}
      <div className="space-y-3">
        {filteredAlertas.length === 0 ? (
          <Card>
            <CardContent className="pt-6 text-center py-12">
              <AlertTriangle className="w-12 h-12 mx-auto text-slate-300 mb-3" />
              <p className="text-slate-500">No hay alertas que coincidan con los filtros</p>
            </CardContent>
          </Card>
        ) : (
          filteredAlertas.map((alerta) => (
            <AlertaItem 
              key={alerta.id} 
              alerta={alerta}
              onEstadoChange={handleEstadoChange}
            />
          ))
        )}
      </div>
    </div>
  );
};

export default Alertas;
