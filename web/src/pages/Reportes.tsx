import React from 'react';
import { Download, FileText, Calendar } from 'lucide-react';
import { 
  Card, 
  CardContent, 
  CardDescription,
  CardHeader, 
  CardTitle 
} from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Select } from '@/components/ui/select';
import { Input } from '@/components/ui/input';

export const Reportes: React.FC = () => {
  const [tipoReporte, setTipoReporte] = React.useState('alertas');
  const [formato, setFormato] = React.useState('excel');
  const [fechaInicio, setFechaInicio] = React.useState('');
  const [fechaFin, setFechaFin] = React.useState('');

  const handleGenerarReporte = () => {
    console.log('Generando reporte:', {
      tipo: tipoReporte,
      formato,
      fechaInicio,
      fechaFin
    });
    // Aquí iría la lógica para generar el reporte
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-slate-900">Reportes y Exportación</h1>
        <p className="text-slate-500 mt-1">
          Genera informes detallados en formato PDF o Excel
        </p>
      </div>

      {/* Main Form */}
      <Card>
        <CardHeader>
          <CardTitle>Generar Nuevo Reporte</CardTitle>
          <CardDescription>
            Selecciona los parámetros para exportar la información
          </CardDescription>
        </CardHeader>
        <CardContent className="space-y-6">
          {/* Tipo de Reporte */}
          <div className="space-y-2">
            <label className="text-sm font-medium text-slate-700">
              Tipo de Reporte
            </label>
            <Select 
              value={tipoReporte}
              onChange={(e) => setTipoReporte(e.target.value)}
              className="w-full"
            >
              <option value="alertas">Alertas e Incidentes</option>
              <option value="experiencias">Experiencias y Valoraciones</option>
              <option value="rutas">Estadísticas de Rutas</option>
              <option value="usuarios">Actividad de Usuarios</option>
              <option value="general">Reporte General</option>
            </Select>
          </div>

          {/* Formato */}
          <div className="space-y-2">
            <label className="text-sm font-medium text-slate-700">
              Formato de Exportación
            </label>
            <div className="grid grid-cols-2 gap-4">
              <button
                onClick={() => setFormato('excel')}
                className={`p-4 rounded-lg border-2 transition-all ${
                  formato === 'excel'
                    ? 'border-primary-600 bg-primary-50'
                    : 'border-slate-200 hover:border-slate-300'
                }`}
              >
                <FileText className={`w-8 h-8 mx-auto mb-2 ${
                  formato === 'excel' ? 'text-primary-600' : 'text-slate-400'
                }`} />
                <p className="text-sm font-medium">Excel (.xlsx)</p>
                <p className="text-xs text-slate-500 mt-1">
                  Ideal para análisis de datos
                </p>
              </button>
              <button
                onClick={() => setFormato('pdf')}
                className={`p-4 rounded-lg border-2 transition-all ${
                  formato === 'pdf'
                    ? 'border-primary-600 bg-primary-50'
                    : 'border-slate-200 hover:border-slate-300'
                }`}
              >
                <FileText className={`w-8 h-8 mx-auto mb-2 ${
                  formato === 'pdf' ? 'text-primary-600' : 'text-slate-400'
                }`} />
                <p className="text-sm font-medium">PDF</p>
                <p className="text-xs text-slate-500 mt-1">
                  Ideal para presentaciones
                </p>
              </button>
            </div>
          </div>

          {/* Rango de Fechas */}
          <div className="space-y-2">
            <label className="text-sm font-medium text-slate-700">
              Rango de Fechas
            </label>
            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <label className="text-xs text-slate-600">Fecha Inicio</label>
                <Input
                  type="date"
                  value={fechaInicio}
                  onChange={(e) => setFechaInicio(e.target.value)}
                />
              </div>
              <div className="space-y-2">
                <label className="text-xs text-slate-600">Fecha Fin</label>
                <Input
                  type="date"
                  value={fechaFin}
                  onChange={(e) => setFechaFin(e.target.value)}
                />
              </div>
            </div>
          </div>

          {/* Generate Button */}
          <Button 
            className="w-full bg-primary-600 hover:bg-primary-700"
            onClick={handleGenerarReporte}
          >
            <Download className="w-4 h-4 mr-2" />
            Generar y Descargar Reporte
          </Button>
        </CardContent>
      </Card>

      {/* Reportes Recientes */}
      <Card>
        <CardHeader>
          <CardTitle>Reportes Generados Recientemente</CardTitle>
          <CardDescription>
            Historial de exportaciones de los últimos 30 días
          </CardDescription>
        </CardHeader>
        <CardContent>
          <div className="space-y-3">
            {[
              { nombre: 'Alertas_Noviembre_2025.xlsx', fecha: '2025-11-18', tamaño: '245 KB' },
              { nombre: 'Experiencias_Octubre_2025.pdf', fecha: '2025-11-15', tamaño: '1.2 MB' },
              { nombre: 'Reporte_General_Q3_2025.xlsx', fecha: '2025-11-10', tamaño: '512 KB' },
            ].map((reporte, i) => (
              <div 
                key={i}
                className="flex items-center justify-between p-4 border border-slate-200 rounded-lg hover:bg-slate-50 transition-colors"
              >
                <div className="flex items-center space-x-3">
                  <div className="w-10 h-10 bg-primary-100 rounded-lg flex items-center justify-center">
                    <FileText className="w-5 h-5 text-primary-600" />
                  </div>
                  <div>
                    <p className="text-sm font-medium text-slate-900">
                      {reporte.nombre}
                    </p>
                    <div className="flex items-center space-x-3 text-xs text-slate-500 mt-1">
                      <span className="flex items-center">
                        <Calendar className="w-3 h-3 mr-1" />
                        {new Date(reporte.fecha).toLocaleDateString('es-ES')}
                      </span>
                      <span>{reporte.tamaño}</span>
                    </div>
                  </div>
                </div>
                <Button size="sm" variant="ghost">
                  <Download className="w-4 h-4" />
                </Button>
              </div>
            ))}
          </div>
        </CardContent>
      </Card>
    </div>
  );
};

export default Reportes;
