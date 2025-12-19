import React, { useState } from 'react';
import { 
  Plus, 
  Edit, 
  Trash2, 
  Shield,
  Mail,
  Calendar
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
  DialogFooter,
} from '@/components/ui/dialog';

// Mock data
const mockAdmins = [
  {
    id: 'admin1',
    nombre: 'Alcaldía de Zapatoca',
    email: 'admin@zapatoca.gov.co',
    role: 'ADMIN_LOCAL',
    rutasAsignadas: ['Ruta de los Santos', 'Camino del Tabaco'],
    fechaCreacion: '2025-01-15',
  },
  {
    id: 'admin2',
    nombre: 'Alcaldía de Barichara',
    email: 'admin@barichara.gov.co',
    role: 'ADMIN_LOCAL',
    rutasAsignadas: ['Camino Real'],
    fechaCreacion: '2025-02-10',
  },
  {
    id: 'admin3',
    nombre: 'Secretaría de Turismo',
    email: 'turismo@santander.gov.co',
    role: 'ADMIN_LOCAL',
    rutasAsignadas: ['Sendero El Bosque', 'Ruta del Agua'],
    fechaCreacion: '2025-03-05',
  },
];

const mockRutas = [
  { id: 'r1', nombre: 'Ruta de los Santos' },
  { id: 'r2', nombre: 'Camino Real' },
  { id: 'r3', nombre: 'Sendero El Bosque' },
  { id: 'r4', nombre: 'Camino del Tabaco' },
  { id: 'r5', nombre: 'Ruta del Agua' },
  { id: 'r6', nombre: 'Sendero de las Aves' },
];

const mockMunicipios = [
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

interface UserFormModalProps {
  isOpen: boolean;
  onClose: () => void;
  editingUser?: typeof mockAdmins[0] | null;
}

const UserFormModal: React.FC<UserFormModalProps> = ({ 
  isOpen, 
  onClose,
  editingUser 
}) => {
  const [selectedMunicipios, setSelectedMunicipios] = useState<string[]>(
    editingUser?.rutasAsignadas || []
  );

  const toggleMunicipio = (municipio: string) => {
    setSelectedMunicipios(prev =>
      prev.includes(municipio)
        ? prev.filter(m => m !== municipio)
        : [...prev, municipio]
    );
  };

  return (
    <Dialog open={isOpen} onOpenChange={onClose}>
      <DialogContent className="max-w-2xl">
        <DialogHeader>
          <DialogTitle>
            {editingUser ? 'Editar Administrador' : 'Crear Nuevo Administrador'}
          </DialogTitle>
          <DialogDescription>
            Complete la información del administrador local
          </DialogDescription>
        </DialogHeader>

        <div className="space-y-6">
          {/* Basic Info */}
          <div className="space-y-4">
            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Nombre de la Entidad
              </label>
              <Input 
                placeholder="Ej: Alcaldía de Zapatoca"
                defaultValue={editingUser?.nombre}
              />
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Correo Electrónico
              </label>
              <Input 
                type="email"
                placeholder="admin@ejemplo.gov.co"
                defaultValue={editingUser?.email}
              />
            </div>

            {!editingUser && (
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Contraseña Temporal
                </label>
                <Input 
                  type="password"
                  placeholder="Mínimo 8 caracteres"
                />
                <p className="text-xs text-slate-500">
                  El usuario deberá cambiar esta contraseña en su primer inicio de sesión
                </p>
              </div>
            )}
          </div>

          {/* Permisos - Municipios Asignados */}
          <div className="space-y-3">
            <div className="flex items-center justify-between">
              <label className="text-sm font-medium text-slate-700">
                Municipios Asignados
              </label>
              <Badge variant="secondary">
                {selectedMunicipios.length} seleccionados
              </Badge>
            </div>
            <p className="text-sm text-slate-500">
              Selecciona los municipios que este administrador podrá gestionar. 
              Tendrá acceso a todas las rutas que inicien o terminen en estos municipios.
            </p>

            <div className="border border-slate-200 rounded-lg p-4 max-h-64 overflow-y-auto">
              <div className="grid grid-cols-2 gap-2">
                {mockMunicipios.map((municipio) => (
                  <label
                    key={municipio}
                    className="flex items-center space-x-2 p-2 rounded-lg hover:bg-slate-50 cursor-pointer transition-colors"
                  >
                    <input
                      type="checkbox"
                      checked={selectedMunicipios.includes(municipio)}
                      onChange={() => toggleMunicipio(municipio)}
                      className="w-4 h-4 text-primary-600 border-slate-300 rounded focus:ring-primary-600 focus:ring-2"
                    />
                    <span className="text-sm text-slate-700">
                      {municipio}
                    </span>
                  </label>
                ))}
              </div>
            </div>
          </div>

          {/* Info Box */}
          <div className="bg-blue-50 border border-blue-200 rounded-lg p-4">
            <p className="text-sm text-blue-800">
              <strong>Nota:</strong> Los administradores locales solo podrán ver y gestionar
              las rutas, alertas, experiencias y contenido relacionado con los municipios asignados.
            </p>
          </div>
        </div>

        <DialogFooter>
          <Button variant="outline" onClick={onClose}>
            Cancelar
          </Button>
          <Button className="bg-primary-600 hover:bg-primary-700">
            {editingUser ? 'Guardar Cambios' : 'Crear Administrador'}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
};

export const Usuarios: React.FC = () => {
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [editingUser, setEditingUser] = useState<typeof mockAdmins[0] | null>(null);

  const handleEdit = (user: typeof mockAdmins[0]) => {
    setEditingUser(user);
    setIsModalOpen(true);
  };

  const handleCloseModal = () => {
    setIsModalOpen(false);
    setEditingUser(null);
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-slate-900">Gestión de Usuarios</h1>
          <p className="text-slate-500 mt-1">
            Administra las cuentas de administradores locales
          </p>
        </div>
        <Button 
          className="bg-primary-600 hover:bg-primary-700"
          onClick={() => setIsModalOpen(true)}
        >
          <Plus className="w-4 h-4 mr-2" />
          Nuevo Administrador
        </Button>
      </div>

      {/* Stats */}
      <div className="grid gap-4 md:grid-cols-3">
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-slate-600">Total Admins</p>
                <p className="text-3xl font-bold text-slate-900">{mockAdmins.length}</p>
              </div>
              <div className="w-12 h-12 bg-primary-100 rounded-full flex items-center justify-center">
                <Shield className="w-6 h-6 text-primary-600" />
              </div>
            </div>
          </CardContent>
        </Card>
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-slate-600">Rutas Asignadas</p>
                <p className="text-3xl font-bold text-slate-900">
                  {new Set(mockAdmins.flatMap(a => a.rutasAsignadas)).size}
                </p>
              </div>
              <div className="w-12 h-12 bg-green-100 rounded-full flex items-center justify-center">
                <Shield className="w-6 h-6 text-green-600" />
              </div>
            </div>
          </CardContent>
        </Card>
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-slate-600">Activos Este Mes</p>
                <p className="text-3xl font-bold text-slate-900">{mockAdmins.length}</p>
              </div>
              <div className="w-12 h-12 bg-blue-100 rounded-full flex items-center justify-center">
                <Calendar className="w-6 h-6 text-blue-600" />
              </div>
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Table */}
      <Card>
        <CardHeader>
          <CardTitle>Administradores Registrados</CardTitle>
        </CardHeader>
        <CardContent>
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Nombre</TableHead>
                <TableHead>Correo</TableHead>
                <TableHead>Rol</TableHead>
                <TableHead>Rutas Asignadas</TableHead>
                <TableHead>Fecha Creación</TableHead>
                <TableHead className="text-right">Acciones</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {mockAdmins.map((admin) => (
                <TableRow key={admin.id}>
                  <TableCell className="font-medium">
                    <div className="flex items-center space-x-2">
                      <div className="w-8 h-8 bg-primary-100 rounded-full flex items-center justify-center">
                        <Shield className="w-4 h-4 text-primary-600" />
                      </div>
                      <span>{admin.nombre}</span>
                    </div>
                  </TableCell>
                  <TableCell>
                    <div className="flex items-center space-x-2 text-slate-600">
                      <Mail className="w-4 h-4" />
                      <span className="text-sm">{admin.email}</span>
                    </div>
                  </TableCell>
                  <TableCell>
                    <Badge variant="secondary">Admin Local</Badge>
                  </TableCell>
                  <TableCell>
                    <div className="flex flex-wrap gap-1">
                      {admin.rutasAsignadas.slice(0, 2).map((ruta, i) => (
                        <Badge key={i} variant="outline" className="text-xs">
                          {ruta}
                        </Badge>
                      ))}
                      {admin.rutasAsignadas.length > 2 && (
                        <Badge variant="outline" className="text-xs">
                          +{admin.rutasAsignadas.length - 2}
                        </Badge>
                      )}
                    </div>
                  </TableCell>
                  <TableCell className="text-sm text-slate-600">
                    {new Date(admin.fechaCreacion).toLocaleDateString('es-ES', {
                      day: 'numeric',
                      month: 'short',
                      year: 'numeric'
                    })}
                  </TableCell>
                  <TableCell className="text-right">
                    <div className="flex justify-end gap-2">
                      <Button 
                        variant="ghost" 
                        size="sm"
                        onClick={() => handleEdit(admin)}
                      >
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
      <UserFormModal 
        isOpen={isModalOpen} 
        onClose={handleCloseModal}
        editingUser={editingUser}
      />
    </div>
  );
};

export default Usuarios;
