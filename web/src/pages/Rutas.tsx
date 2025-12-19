import React, { useState } from 'react';
import { 
  Plus, 
  Search, 
  Edit, 
  Trash2, 
  MapPin,
  Upload,
  Image as ImageIcon,
  CheckCircle,
  AlertCircle,
  Loader2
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
import { createRuta, RutaFormData } from '@/services/rutaService';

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

interface RutaFormModalProps {
  isOpen: boolean;
  onClose: () => void;
  onSuccess?: () => void;
}

const RutaFormModal: React.FC<RutaFormModalProps> = ({ 
  isOpen, 
  onClose,
  onSuccess
}) => {
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [submitError, setSubmitError] = useState<string | null>(null);
  const [submitSuccess, setSubmitSuccess] = useState(false);

  // Form state
  const [formData, setFormData] = useState({
    nombre_es: '',
    nombre_en: '',
    nombre_fr: '',
    descripcion_es: '',
    descripcion_en: '',
    descripcion_fr: '',
    municipio_origen: '',
    municipio_destino: '',
    dificultad_es: '',
    distancia_km: '',
    duracion_horas: '',
  });

  // File state
  const [kmzFile, setKmzFile] = useState<File | null>(null);
  const [bannerImage, setBannerImage] = useState<File | null>(null);
  const [mapaImage, setMapaImage] = useState<File | null>(null);
  const [elevacionImage, setElevacionImage] = useState<File | null>(null);

  const handleInputChange = (field: string, value: string) => {
    setFormData(prev => ({ ...prev, [field]: value }));
  };

  const validateForm = (): string | null => {
    if (!formData.nombre_es || !formData.nombre_en || !formData.nombre_fr) {
      return 'Por favor complete todos los nombres (Español, Inglés, Francés)';
    }
    if (!formData.descripcion_es || !formData.descripcion_en || !formData.descripcion_fr) {
      return 'Por favor complete todas las descripciones';
    }
    if (!formData.municipio_origen || !formData.municipio_destino) {
      return 'Por favor seleccione municipio de origen y destino';
    }
    if (!formData.dificultad_es) {
      return 'Por favor seleccione la dificultad';
    }
    if (!formData.distancia_km || parseFloat(formData.distancia_km) <= 0) {
      return 'Por favor ingrese una distancia válida';
    }
    if (!formData.duracion_horas || parseFloat(formData.duracion_horas) <= 0) {
      return 'Por favor ingrese una duración válida';
    }
    if (!kmzFile) {
      return 'Por favor suba el archivo KMZ con las coordenadas de la ruta';
    }
    if (!bannerImage || !mapaImage || !elevacionImage) {
      return 'Por favor suba las 3 imágenes requeridas (Banner, Mapa, Elevación)';
    }
    return null;
  };

  const handleSubmit = async () => {
    setSubmitError(null);
    
    const validationError = validateForm();
    if (validationError) {
      setSubmitError(validationError);
      return;
    }

    setIsSubmitting(true);

    try {
      const dificultadMap: { [key: string]: { en: string, fr: string } } = {
        'FACIL': { en: 'EASY', fr: 'FACILE' },
        'MODERADA': { en: 'MODERATE', fr: 'MODEREE' },
        'DIFICIL': { en: 'DIFFICULT', fr: 'DIFFICILE' }
      };

      const dificultadTranslations = dificultadMap[formData.dificultad_es] || { en: formData.dificultad_es, fr: formData.dificultad_es };

      const rutaData: RutaFormData = {
        nombre_i18n: {
          es: formData.nombre_es,
          en: formData.nombre_en,
          fr: formData.nombre_fr,
        },
        descripcion_i18n: {
          es: formData.descripcion_es,
          en: formData.descripcion_en,
          fr: formData.descripcion_fr,
        },
        dificultad_i18n: {
          es: formData.dificultad_es,
          en: dificultadTranslations.en,
          fr: dificultadTranslations.fr,
        },
        municipio_origen: formData.municipio_origen,
        municipio_destino: formData.municipio_destino,
        distancia_km: parseFloat(formData.distancia_km),
        duracion_horas: parseFloat(formData.duracion_horas),
        kmz_file: kmzFile!,
        banner_image: bannerImage!,
        mapa_image: mapaImage!,
        elevacion_image: elevacionImage!,
      };

      await createRuta(rutaData);
      
      setSubmitSuccess(true);
      setTimeout(() => {
        onSuccess?.();
        onClose();
        // Reset form
        setFormData({
          nombre_es: '', nombre_en: '', nombre_fr: '',
          descripcion_es: '', descripcion_en: '', descripcion_fr: '',
          municipio_origen: '', municipio_destino: '',
          dificultad_es: '',
          distancia_km: '', duracion_horas: '',
        });
        setKmzFile(null);
        setBannerImage(null);
        setMapaImage(null);
        setElevacionImage(null);
        setSubmitSuccess(false);
      }, 1500);
    } catch (error: any) {
      console.error('Error creating route:', error);
      setSubmitError(error.response?.data?.detail || 'Error al crear la ruta. Por favor intente nuevamente.');
    } finally {
      setIsSubmitting(false);
    }
  };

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
                  Nombre (Español) <span className="text-red-500">*</span>
                </label>
                <Input 
                  placeholder="Ej: Ruta de los Santos" 
                  value={formData.nombre_es}
                  onChange={(e) => handleInputChange('nombre_es', e.target.value)}
                />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Nombre (Inglés) <span className="text-red-500">*</span>
                </label>
                <Input 
                  placeholder="Ej: Saints Route" 
                  value={formData.nombre_en}
                  onChange={(e) => handleInputChange('nombre_en', e.target.value)}
                />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Nombre (Francés) <span className="text-red-500">*</span>
                </label>
                <Input 
                  placeholder="Ej: Route des Saints" 
                  value={formData.nombre_fr}
                  onChange={(e) => handleInputChange('nombre_fr', e.target.value)}
                />
              </div>
            </div>

            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Municipio de Origen <span className="text-red-500">*</span>
                </label>
                <Select 
                  value={formData.municipio_origen}
                  onChange={(e) => handleInputChange('municipio_origen', e.target.value)}
                >
                  <option value="">Seleccionar...</option>
                  <option value="Zapatoca">Zapatoca</option>
                  <option value="La Fuente">La Fuente</option>
                  <option value="Guane">Guane</option>
                  <option value="Barichara">Barichara</option>
                  <option value="Villanueva">Villanueva</option>
                  <option value="Jordán">Jordán</option>
                  <option value="Los Santos">Los Santos</option>
                  <option value="Aratoca">Aratoca</option>
                  <option value="San Miguel">San Miguel</option>
                  <option value="Laguna">Laguna</option>
                  <option value="Molagavita">Molagavita</option>
                  <option value="Cepitá">Cepitá</option>
                  <option value="El Pescadero">El Pescadero</option>
                  <option value="La Mesa">La Mesa</option>
                </Select>
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Municipio de Destino <span className="text-red-500">*</span>
                </label>
                <Select 
                  value={formData.municipio_destino}
                  onChange={(e) => handleInputChange('municipio_destino', e.target.value)}
                >
                  <option value="">Seleccionar...</option>
                  <option value="Zapatoca">Zapatoca</option>
                  <option value="La Fuente">La Fuente</option>
                  <option value="Guane">Guane</option>
                  <option value="Barichara">Barichara</option>
                  <option value="Villanueva">Villanueva</option>
                  <option value="Jordán">Jordán</option>
                  <option value="Los Santos">Los Santos</option>
                  <option value="Aratoca">Aratoca</option>
                  <option value="San Miguel">San Miguel</option>
                  <option value="Laguna">Laguna</option>
                  <option value="Molagavita">Molagavita</option>
                  <option value="Cepitá">Cepitá</option>
                  <option value="El Pescadero">El Pescadero</option>
                  <option value="La Mesa">La Mesa</option>
                </Select>
              </div>
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Descripción (Español) <span className="text-red-500">*</span>
              </label>
              <Textarea 
                placeholder="Describe la ruta en español..." 
                rows={3}
                value={formData.descripcion_es}
                onChange={(e) => handleInputChange('descripcion_es', e.target.value)}
              />
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Descripción (Inglés) <span className="text-red-500">*</span>
              </label>
              <Textarea 
                placeholder="Describe the route in English..." 
                rows={3}
                value={formData.descripcion_en}
                onChange={(e) => handleInputChange('descripcion_en', e.target.value)}
              />
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Descripción (Francés) <span className="text-red-500">*</span>
              </label>
              <Textarea 
                placeholder="Décrivez l'itinéraire en français..." 
                rows={3}
                value={formData.descripcion_fr}
                onChange={(e) => handleInputChange('descripcion_fr', e.target.value)}
              />
            </div>

            <div className="grid grid-cols-3 gap-4">
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Dificultad <span className="text-red-500">*</span>
                </label>
                <Select 
                  value={formData.dificultad_es}
                  onChange={(e) => handleInputChange('dificultad_es', e.target.value)}
                >
                  <option value="">Seleccionar...</option>
                  <option value="FACIL">Fácil</option>
                  <option value="MODERADA">Moderada</option>
                  <option value="DIFICIL">Difícil</option>
                </Select>
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Distancia (km) <span className="text-red-500">*</span>
                </label>
                <Input 
                  type="number" 
                  step="0.1" 
                  placeholder="12.5" 
                  value={formData.distancia_km}
                  onChange={(e) => handleInputChange('distancia_km', e.target.value)}
                />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Duración (horas) <span className="text-red-500">*</span>
                </label>
                <Input 
                  type="number" 
                  step="0.5" 
                  placeholder="4.5" 
                  value={formData.duracion_horas}
                  onChange={(e) => handleInputChange('duracion_horas', e.target.value)}
                />
              </div>
            </div>
          </TabsContent>

          {/* Tab 2: Multimedia */}
          <TabsContent value="multimedia" className="space-y-4">
            <div className="bg-blue-50 border border-blue-200 rounded-lg p-4 mb-4">
              <p className="text-sm text-blue-800">
                <strong>Imágenes requeridas:</strong> Sube 3 imágenes. El sistema las renombrará automáticamente 
                independiente del nombre original del archivo.
              </p>
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Imágenes de la Ruta (3 requeridas) <span className="text-red-500">*</span>
              </label>
              <div className="grid grid-cols-3 gap-4">
                {[
                  { 
                    key: 'banner', 
                    title: 'Imagen de Portada',
                    hint: 'Foto principal que aparece en la lista de rutas',
                    icon: '🖼️',
                    file: bannerImage,
                    setFile: setBannerImage
                  },
                  { 
                    key: 'mapa', 
                    title: 'Mapa de la Ruta',
                    hint: 'Mapa topográfico o ilustración del recorrido',
                    icon: '🗺️',
                    file: mapaImage,
                    setFile: setMapaImage
                  },
                  { 
                    key: 'elevacion', 
                    title: 'Perfil de Elevación',
                    hint: 'Gráfico que muestra cambios de altitud',
                    icon: '📈',
                    file: elevacionImage,
                    setFile: setElevacionImage
                  }
                ].map((image, i) => (
                  <div key={i} className="space-y-2">
                    <div className={`aspect-video border-2 border-dashed rounded-lg flex flex-col items-center justify-center hover:border-primary-600 transition-colors cursor-pointer p-4 relative group ${
                      image.file ? 'border-green-500 bg-green-50' : 'border-slate-300'
                    }`}>
                      <div className="text-3xl mb-2">{image.icon}</div>
                      <p className="text-sm text-slate-700 font-semibold text-center mb-1">
                        {image.title}
                      </p>
                      <p className="text-xs text-slate-500 text-center mb-2 px-2">
                        {image.hint}
                      </p>
                      <input
                        type="file"
                        accept="image/png,image/jpeg,image/jpg"
                        className="hidden"
                        id={`image-${image.key}`}
                        onChange={(e) => {
                          const file = e.target.files?.[0];
                          if (file) {
                            image.setFile(file);
                          }
                        }}
                      />
                      <label 
                        htmlFor={`image-${image.key}`}
                        className="text-xs text-white bg-primary-600 hover:bg-primary-700 px-3 py-1.5 rounded-md cursor-pointer transition-colors"
                      >
                        {image.file ? 'Cambiar Imagen' : 'Seleccionar Imagen'}
                      </label>
                      {image.file && (
                        <p className="text-xs text-green-600 mt-2 font-medium">
                          ✓ {image.file.name}
                        </p>
                      )}
                      <p className="text-xs text-slate-400 mt-2">
                        Se guardará como: {image.key}.png
                      </p>
                    </div>
                  </div>
                ))}
              </div>
              <p className="text-xs text-slate-500">
                📌 Los archivos se renombrarán automáticamente a banner.png, mapa.png y elevacion.png
              </p>
            </div>
          </TabsContent>

          {/* Tab 3: Mapa y Servicios */}
          <TabsContent value="mapa" className="space-y-4">
            {/* KMZ File Upload */}
            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Archivo KMZ de la Ruta <span className="text-red-500">*</span>
              </label>
              <p className="text-xs text-slate-500 mb-2">
                Sube un archivo KMZ con las coordenadas del trail. El sistema extraerá automáticamente las coordenadas.
              </p>
              <div className={`border-2 border-dashed rounded-xl p-6 text-center hover:border-primary-600 transition-colors cursor-pointer ${
                kmzFile ? 'border-green-500 bg-green-50' : 'border-slate-300'
              }`}>
                <Upload className={`w-10 h-10 mx-auto mb-2 ${kmzFile ? 'text-green-600' : 'text-slate-400'}`} />
                <p className="text-sm text-slate-600 mb-1">
                  {kmzFile ? `✓ ${kmzFile.name}` : 'Arrastra y suelta tu archivo KMZ aquí'}
                </p>
                <p className="text-xs text-slate-400">
                  {kmzFile ? 'Click para cambiar el archivo' : 'o haz clic para seleccionar (KMZ hasta 10MB)'}
                </p>
                <input
                  type="file"
                  accept=".kmz"
                  className="hidden"
                  id="kmz-file-input"
                  onChange={(e) => {
                    const file = e.target.files?.[0];
                    if (file) {
                      setKmzFile(file);
                    }
                  }}
                />
                <label 
                  htmlFor="kmz-file-input"
                  className="text-sm text-primary-600 cursor-pointer mt-2 hover:underline inline-block"
                >
                  {kmzFile ? 'Cambiar archivo' : 'Seleccionar archivo'}
                </label>
              </div>
            </div>

            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <label className="text-sm font-medium text-slate-700">
                  Vista Previa del Mapa
                </label>
                <div className="aspect-square bg-slate-100 rounded-xl flex items-center justify-center border-2 border-slate-200">
                  <div className="text-center">
                    <MapPin className="w-12 h-12 mx-auto text-slate-400 mb-2" />
                    <p className="text-sm text-slate-600">Mapa Interactivo</p>
                    <p className="text-xs text-slate-400">
                      Se mostrará después de subir el KMZ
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
            <div className="bg-yellow-50 border border-yellow-200 rounded-lg p-4 mb-4">
              <p className="text-sm text-yellow-800">
                <strong>Sección Opcional:</strong> Los datos de conectividad son opcionales. 
                Puedes crear una ruta sin subir estos datos.
              </p>
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium text-slate-700">
                Datos de Conectividad Oficial (Opcional)
              </label>
              <p className="text-sm text-slate-500">
                Sube un archivo CSV o Excel con los datos de cobertura móvil
              </p>
              <div className="border-2 border-dashed border-slate-300 rounded-xl p-8 text-center hover:border-primary-600 transition-colors cursor-pointer">
                <Upload className="w-12 h-12 mx-auto text-slate-400 mb-3" />
                <p className="text-sm text-slate-600 mb-1">
                  Arrastra y suelta tu archivo aquí (opcional)
                </p>
                <p className="text-xs text-slate-400">
                  Formato: CSV o XLSX (Columnas: lat, lng, operador, señal, tecnología)
                </p>
                <input
                  type="file"
                  accept=".csv,.xlsx"
                  className="hidden"
                  id="connectivity-file"
                  onChange={(e) => {
                    const file = e.target.files?.[0];
                    if (file) {
                      console.log('Connectivity file selected:', file.name);
                      // TODO: Handle connectivity file upload
                    }
                  }}
                />
                <label 
                  htmlFor="connectivity-file"
                  className="text-sm text-primary-600 cursor-pointer mt-2 hover:underline inline-block"
                >
                  Seleccionar archivo
                </label>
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

        {/* Error Message */}
        {submitError && (
          <div className="flex items-start gap-2 p-4 bg-red-50 border border-red-200 rounded-lg">
            <AlertCircle className="w-5 h-5 text-red-600 flex-shrink-0 mt-0.5" />
            <p className="text-sm text-red-800">{submitError}</p>
          </div>
        )}

        {/* Success Message */}
        {submitSuccess && (
          <div className="flex items-start gap-2 p-4 bg-green-50 border border-green-200 rounded-lg">
            <CheckCircle className="w-5 h-5 text-green-600 flex-shrink-0 mt-0.5" />
            <p className="text-sm text-green-800">¡Ruta creada exitosamente!</p>
          </div>
        )}

        <DialogFooter>
          <Button variant="outline" onClick={onClose} disabled={isSubmitting}>
            Cancelar
          </Button>
          <Button 
            className="bg-primary-600 hover:bg-primary-700"
            onClick={handleSubmit}
            disabled={isSubmitting}
          >
            {isSubmitting ? (
              <>
                <Loader2 className="w-4 h-4 mr-2 animate-spin" />
                Guardando...
              </>
            ) : (
              'Guardar Ruta'
            )}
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
        onSuccess={() => {
          // TODO: Refresh routes list from API
          console.log('Route created successfully, refresh list');
        }}
      />
    </div>
  );
};

export default Rutas;
