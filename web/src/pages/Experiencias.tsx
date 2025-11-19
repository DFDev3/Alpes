import React from 'react';
import { Star, User, MapPin, Calendar, Search } from 'lucide-react';
import { 
  Card, 
  CardContent, 
  CardHeader, 
  CardTitle 
} from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Input } from '@/components/ui/input';
import { Select } from '@/components/ui/select';

const mockExperiencias = [
  {
    id: 'e1',
    ruta: 'Ruta de los Santos',
    turista: 'Ana Martínez',
    texto: '¡Experiencia increíble! Las vistas desde el mirador son espectaculares. Muy bien señalizado y el camino está en excelente estado.',
    calificacion: 5,
    fecha: '2025-11-18T10:00:00Z',
    imagenes: ['https://via.placeholder.com/400x300'],
  },
  {
    id: 'e2',
    ruta: 'Camino Real',
    turista: 'Carlos López',
    texto: 'Hermoso recorrido histórico. Recomiendo llevar suficiente agua y protección solar.',
    calificacion: 4,
    fecha: '2025-11-17T14:30:00Z',
    imagenes: [],
  },
  {
    id: 'e3',
    ruta: 'Sendero El Bosque',
    turista: 'Laura Gómez',
    texto: 'Perfecto para familias. El sendero es fácil y hay áreas de descanso muy cómodas.',
    calificacion: 5,
    fecha: '2025-11-16T09:15:00Z',
    imagenes: [],
  },
];

const renderStars = (rating: number) => {
  return (
    <div className="flex space-x-1">
      {[1, 2, 3, 4, 5].map((star) => (
        <Star
          key={star}
          className={`w-4 h-4 ${
            star <= rating 
              ? 'fill-yellow-400 text-yellow-400' 
              : 'text-slate-300'
          }`}
        />
      ))}
    </div>
  );
};

export const Experiencias: React.FC = () => {
  const [searchTerm, setSearchTerm] = React.useState('');
  const [calificacionFilter, setCalificacionFilter] = React.useState('');

  const filteredExperiencias = mockExperiencias.filter(exp => {
    const matchesSearch = exp.ruta.toLowerCase().includes(searchTerm.toLowerCase()) ||
                         exp.turista.toLowerCase().includes(searchTerm.toLowerCase());
    const matchesCalificacion = !calificacionFilter || 
                               exp.calificacion >= parseInt(calificacionFilter);
    return matchesSearch && matchesCalificacion;
  });

  const avgRating = (
    mockExperiencias.reduce((sum, exp) => sum + exp.calificacion, 0) / 
    mockExperiencias.length
  ).toFixed(1);

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-slate-900">Experiencias de Turistas</h1>
        <p className="text-slate-500 mt-1">
          Valoraciones y comentarios de los visitantes
        </p>
      </div>

      {/* Stats */}
      <div className="grid gap-4 md:grid-cols-3">
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-slate-600">Total Experiencias</p>
                <p className="text-3xl font-bold text-slate-900">{mockExperiencias.length}</p>
              </div>
              <div className="w-12 h-12 bg-green-100 rounded-full flex items-center justify-center">
                <Star className="w-6 h-6 text-green-600" />
              </div>
            </div>
          </CardContent>
        </Card>
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-slate-600">Calificación Promedio</p>
                <div className="flex items-center space-x-2 mt-1">
                  <p className="text-3xl font-bold text-slate-900">{avgRating}</p>
                  {renderStars(Math.round(parseFloat(avgRating)))}
                </div>
              </div>
            </div>
          </CardContent>
        </Card>
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-slate-600">5 Estrellas</p>
                <p className="text-3xl font-bold text-slate-900">
                  {mockExperiencias.filter(e => e.calificacion === 5).length}
                </p>
              </div>
              <div className="w-12 h-12 bg-yellow-100 rounded-full flex items-center justify-center">
                <Star className="w-6 h-6 text-yellow-600 fill-yellow-600" />
              </div>
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Filters */}
      <Card>
        <CardContent className="pt-6">
          <div className="flex flex-col sm:flex-row gap-4">
            <div className="flex-1 relative">
              <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 w-4 h-4 text-slate-400" />
              <Input
                placeholder="Buscar por ruta o turista..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="pl-10"
              />
            </div>
            <Select 
              value={calificacionFilter}
              onChange={(e) => setCalificacionFilter(e.target.value)}
              className="w-full sm:w-48"
            >
              <option value="">Todas las calificaciones</option>
              <option value="5">5 estrellas</option>
              <option value="4">4+ estrellas</option>
              <option value="3">3+ estrellas</option>
            </Select>
          </div>
        </CardContent>
      </Card>

      {/* Experiencias Grid */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
        {filteredExperiencias.map((exp) => (
          <Card key={exp.id} className="hover:shadow-lg transition-shadow">
            <CardHeader>
              <div className="flex items-start justify-between mb-2">
                <div className="flex-1">
                  <CardTitle className="text-lg">{exp.ruta}</CardTitle>
                  {renderStars(exp.calificacion)}
                </div>
              </div>
              <div className="flex items-center space-x-2 text-sm text-slate-500">
                <User className="w-4 h-4" />
                <span>{exp.turista}</span>
              </div>
            </CardHeader>
            <CardContent>
              <p className="text-sm text-slate-600 mb-4">
                "{exp.texto}"
              </p>
              {exp.imagenes.length > 0 && (
                <img
                  src={exp.imagenes[0]}
                  alt="Experiencia"
                  className="w-full h-40 object-cover rounded-lg mb-3"
                />
              )}
              <div className="flex items-center text-xs text-slate-400">
                <Calendar className="w-3 h-3 mr-1" />
                {new Date(exp.fecha).toLocaleDateString('es-ES', {
                  day: 'numeric',
                  month: 'long',
                  year: 'numeric'
                })}
              </div>
            </CardContent>
          </Card>
        ))}
      </div>
    </div>
  );
};

export default Experiencias;
