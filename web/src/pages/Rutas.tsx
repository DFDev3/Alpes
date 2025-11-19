import React, { useState } from 'react';
import { 
  Plus, 
  Search, 
  Edit, 
  Trash2, 
  MapPin,
  Upload,
  Image as ImageIcon
} from 'lucide-react';
import { 
  Card, 
  CardContent, 
  CardHeader, 
  CardTitle 
} from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Input } from '@/components/ui/input';
import { Button } from '@/components/ui/button';
import { Select } from '@/components/ui/select';
import { Textarea } from '@/components/ui/textarea';
import { 
  Table, 
  TableBody, 
  TableCell, 
  TableHead, 
  TableHeader, 
  TableRow 
} from '@/components/ui/table';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
  DialogFooter,
} from '@/components/ui/dialog';
import {
  Tabs,
  TabsContent,
  TabsList,
  TabsTrigger,
} from '@/components/ui/tabs';

// Mock data
const mockRutas = [
  {
    id: 'r1',
    nombre: 'Ruta de los Santos',
    municipio: 'Zapatoca',
    dificultad: 'DIFICIL',
    distancia: 12.5,
    duracion: 4.5,
    estado: 'Activa',
  },
  {
    id: 'r2',
    nombre: 'Camino Real',
    municipio: 'Barichara',
    dificultad: 'MODERADA',
    distancia: 8.2,
    duracion: 3.0,
    estado: 'Activa',
  },
  {
    id: 'r3',
    nombre: 'Sendero El Bosque',
    municipio: 'San Gil',
    dificultad: 'FACIL',
    distancia: 5.0,
    duracion: 2.0,
    estado: 'Activa',
  },
];

const RutaFormModal: React.FC<{ isOpen: boolean; onClose: () => void }> = ({ 
  isOpen, 
  onClose 
}) => {
  return (
    <Dialog open={isOpen} onOpenChange={onClose}>
      <DialogContent className="max-w-4xl">
        <DialogHeader>
          <DialogTitle>Crear Nueva Ruta</DialogTitle>
          <DialogDescription>
            Complete la información de la ruta en las siguientes pestañas
          </DialogDescription>
        </DialogHeader>

        <Tabs defaultValue="general" className="w-full">
          <TabsList className="grid w-full grid-cols-4">
            <TabsTrigger value="general">General</TabsTrigger>
            <TabsTrigger value="multimedia">Multimedia</TabsTrigger>
            <TabsTrigger value="mapa">Mapa y Servicios</TabsTrigger>
            <TabsTrigger value="conectividad">Conectividad</TabsTrigger>
          </TabsList>

          {/* Tab 1: General */}
          <TabsContent value="general" className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Nombre (Español)
                </label>
                <Input placeholder="Ej: Ruta de los Santos" />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Nombre (Inglés)
                </label>
                <Input placeholder="Ej: Saints Route" />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Nombre (Francés)
                </label>
                <Input placeholder="Ej: Route des Saints" />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Municipio
                </label>
                <Select>
                  <option value="">Seleccionar...</option>
                  <option value="zapatoca">Zapatoca</option>
                  <option value="barichara">Barichara</option>
                  <option value="san-gil">San Gil</option>
                </Select>
              </div>
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Descripción (Español)
              </label>
              <Textarea 
                placeholder="Describe la ruta en español..." 
                rows={3}
              />
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Descripción (Inglés)
              </label>
              <Textarea 
                placeholder="Describe the route in English..." 
                rows={3}
              />
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Descripción (Francés)
              </label>
              <Textarea 
                placeholder="Décrivez l'itinéraire en français..." 
                rows={3}
              />
            </div>

            <div className="grid grid-cols-3 gap-4">
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Dificultad
                </label>
                <Select>
                  <option value="">Seleccionar...</option>
                  <option value="FACIL">Fácil</option>
                  <option value="MODERADA">Moderada</option>
                  <option value="DIFICIL">Difícil</option>
                </Select>
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Distancia (km)
                </label>
                <Input type="number" step="0.1" placeholder="12.5" />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Duración (horas)
                </label>
                <Input type="number" step="0.5" placeholder="4.5" />
              </div>
            </div>
          </TabsContent>

          {/* Tab 2: Multimedia */}
          <TabsContent value="multimedia" className="space-y-4">
            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Foto de Portada
              </label>
              <div className="border-2 border-dashed border-slate-300 rounded-xl p-8 text-center hover:border-primary-600 transition-colors cursor-pointer">
                <Upload className="w-12 h-12 mx-auto text-slate-400 mb-3" />
                <p className="text-sm text-slate-600 mb-1">
                  Arrastra y suelta tu imagen aquí
                </p>
                <p className="text-xs text-slate-400">
                  o haz clic para seleccionar (PNG, JPG hasta 5MB)
                </p>
              </div>
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Galería de Imágenes
              </label>
              <div className="grid grid-cols-3 gap-4">
                {[1, 2, 3].map((i) => (
                  <div 
                    key={i}
                    className="aspect-video border-2 border-dashed border-slate-300 rounded-lg flex items-center justify-center hover:border-primary-600 transition-colors cursor-pointer"
                  >
                    <ImageIcon className="w-8 h-8 text-slate-400" />
                  </div>
                ))}
              </div>
              <p className="text-xs text-slate-500">
                Puedes subir hasta 10 imágenes adicionales
              </p>
            </div>
          </TabsContent>

          {/* Tab 3: Mapa y Servicios */}
          <TabsContent value="mapa" className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Mapa y Geofence
                </label>
                <div className="aspect-square bg-slate-100 rounded-xl flex items-center justify-center border-2 border-slate-200">
                  <div className="text-center">
                    <MapPin className="w-12 h-12 mx-auto text-slate-400 mb-2" />
                    <p className="text-sm text-slate-600">Mapa Interactivo</p>
                    <p className="text-xs text-slate-400">
                      Dibuja el perímetro de la ruta
                    </p>
                  </div>
                </div>
              </div>

              <div className="space-y-4">
                <div className="flex items-center justify-between">
                  <label className="text-sm font-medium text-slate-700">
                    Servicios y Puntos de Interés
                  </label>
                  <Button size="sm" className="bg-primary-600 hover:bg-primary-700">
                    <Plus className="w-4 h-4 mr-1" />
                    Añadir Pin
                  </Button>
                </div>

                <div className="space-y-2 max-h-96 overflow-y-auto">
                  {['Policía Zapatoca', 'Hospital Regional', 'Restaurante El Mirador'].map((servicio, i) => (
                    <div 
                      key={i}
                      className="flex items-center justify-between p-3 bg-slate-50 rounded-lg"
                    >
                      <div className="flex items-center space-x-3">
                        <MapPin className="w-4 h-4 text-primary-600" />
                        <div>
                          <p className="text-sm font-medium text-slate-900">
                            {servicio}
                          </p>
                          <p className="text-xs text-slate-500">
                            {i === 0 ? 'POLICIA' : i === 1 ? 'HOSPITAL' : 'RESTAURANTE'}
                          </p>
                        </div>
                      </div>
                      <Button variant="ghost" size="sm">
                        <Trash2 className="w-4 h-4 text-red-600" />
                      </Button>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </TabsContent>

          {/* Tab 4: Conectividad */}
          <TabsContent value="conectividad" className="space-y-4">
            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Datos de Conectividad Oficial
              </label>
              <p className="text-sm text-slate-500">
                Sube un archivo CSV o Excel con los datos de cobertura móvil
              </p>
              <div className="border-2 border-dashed border-slate-300 rounded-xl p-8 text-center hover:border-primary-600 transition-colors cursor-pointer">
                <Upload className="w-12 h-12 mx-auto text-slate-400 mb-3" />
                <p className="text-sm text-slate-600 mb-1">
                  Arrastra y suelta tu archivo aquí
                </p>
                <p className="text-xs text-slate-400">
                  Formato: CSV o XLSX (Columnas: lat, lng, operador, señal, tecnología)
                </p>
              </div>
            </div>

            <div className="bg-blue-50 border border-blue-200 rounded-lg p-4">
              <p className="text-sm text-blue-800">
                <strong>Formato esperado:</strong> El archivo debe contener las columnas:
                latitud, longitud, operador (CLARO/MOVISTAR/TIGO/WOM), nivel_senal (1-5),
                tecnologia (3G/4G/5G)
              </p>
            </div>
          </TabsContent>
        </Tabs>

        <DialogFooter>
          <Button variant="outline" onClick={onClose}>
            Cancelar
          </Button>
          <Button className="bg-primary-600 hover:bg-primary-700">
            Guardar Ruta
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
};

export const Rutas: React.FC = () => {
  const [searchTerm, setSearchTerm] = useState('');
  const [dificultadFilter, setDificultadFilter] = useState('');
  const [isModalOpen, setIsModalOpen] = useState(false);

  const filteredRutas = mockRutas.filter(ruta => {
    const matchesSearch = ruta.nombre.toLowerCase().includes(searchTerm.toLowerCase()) ||
                         ruta.municipio.toLowerCase().includes(searchTerm.toLowerCase());
    const matchesDificultad = !dificultadFilter || ruta.dificultad === dificultadFilter;
    return matchesSearch && matchesDificultad;
  });

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-slate-900">Gestión de Rutas</h1>
          <p className="text-slate-500 mt-1">
            Administra las rutas de senderismo
          </p>
        </div>
        <Button 
          className="bg-primary-600 hover:bg-primary-700"
          onClick={() => setIsModalOpen(true)}
        >
          <Plus className="w-4 h-4 mr-2" />
          Nueva Ruta
        </Button>
      </div>

      {/* Filters */}
      <Card>
        <CardContent className="pt-6">
          <div className="flex flex-col sm:flex-row gap-4">
            <div className="flex-1 relative">
              <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 w-4 h-4 text-slate-400" />
              <Input
                placeholder="Buscar por nombre o municipio..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="pl-10"
              />
            </div>
            <Select 
              value={dificultadFilter}
              onChange={(e) => setDificultadFilter(e.target.value)}
              className="w-full sm:w-48"
            >
              <option value="">Todas las dificultades</option>
              <option value="FACIL">Fácil</option>
              <option value="MODERADA">Moderada</option>
              <option value="DIFICIL">Difícil</option>
            </Select>
          </div>
        </CardContent>
      </Card>

      {/* Table */}
      <Card>
        <CardHeader>
          <CardTitle>Rutas Registradas ({filteredRutas.length})</CardTitle>
        </CardHeader>
        <CardContent>
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Nombre</TableHead>
                <TableHead>Municipio</TableHead>
                <TableHead>Dificultad</TableHead>
                <TableHead>Distancia</TableHead>
                <TableHead>Duración</TableHead>
                <TableHead>Estado</TableHead>
                <TableHead className="text-right">Acciones</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {filteredRutas.map((ruta) => (
                <TableRow key={ruta.id}>
                  <TableCell className="font-medium">{ruta.nombre}</TableCell>
                  <TableCell>{ruta.municipio}</TableCell>
                  <TableCell>
                    <Badge variant={
                      ruta.dificultad === 'FACIL' ? 'success' :
                      ruta.dificultad === 'MODERADA' ? 'warning' : 'danger'
                    }>
                      {ruta.dificultad}
                    </Badge>
                  </TableCell>
                  <TableCell>{ruta.distancia} km</TableCell>
                  <TableCell>{ruta.duracion} hrs</TableCell>
                  <TableCell>
                    <Badge variant="success">{ruta.estado}</Badge>
                  </TableCell>
                  <TableCell className="text-right">
                    <div className="flex justify-end gap-2">
                      <Button variant="ghost" size="sm">
                        <Edit className="w-4 h-4 text-primary-600" />
                      </Button>
                      <Button variant="ghost" size="sm">
                        <Trash2 className="w-4 h-4 text-red-600" />
                      </Button>
                    </div>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </CardContent>
      </Card>

      {/* Modal */}
      <RutaFormModal 
        isOpen={isModalOpen} 
        onClose={() => setIsModalOpen(false)} 
      />
    </div>
  );
};

export default Rutas;
