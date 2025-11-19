import React from 'react';
import { 
  Users, 
  AlertTriangle, 
  Star, 
  Map,
  TrendingUp,
  Clock
} from 'lucide-react';
import { 
  Card, 
  CardContent, 
  CardDescription, 
  CardHeader, 
  CardTitle 
} from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Skeleton } from '@/components/ui/skeleton';
import {
  AreaChart,
  Area,
  PieChart,
  Pie,
  Cell,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer,
} from 'recharts';

// Mock data
const visitorsData = [
  { mes: 'Jun', visitantes: 245 },
  { mes: 'Jul', visitantes: 312 },
  { mes: 'Ago', visitantes: 428 },
  { mes: 'Sep', visitantes: 389 },
  { mes: 'Oct', visitantes: 502 },
  { mes: 'Nov', visitantes: 618 },
];

const alertasData = [
  { tipo: 'Obstáculos', cantidad: 12, color: '#d97706' },
  { tipo: 'Quejas', cantidad: 8, color: '#ef4444' },
  { tipo: 'Incidentes', cantidad: 5, color: '#f59e0b' },
  { tipo: 'Noticias', cantidad: 3, color: '#3b82f6' },
];

const renderCustomLabel = (props: any) => {
  const { cx, cy, midAngle, innerRadius, outerRadius, percent } = props;
  const radius = innerRadius + (outerRadius - innerRadius) * 0.5;
  const x = cx + radius * Math.cos(-midAngle * Math.PI / 180);
  const y = cy + radius * Math.sin(-midAngle * Math.PI / 180);

  return (
    <text 
      x={x} 
      y={y} 
      fill="white" 
      textAnchor={x > cx ? 'start' : 'end'} 
      dominantBaseline="central"
      className="text-xs font-medium"
    >
      {`${(percent * 100).toFixed(0)}%`}
    </text>
  );
};

const recentActivity = [
  { 
    id: 1, 
    tipo: 'OBSTACULO', 
    ruta: 'Ruta de los Santos', 
    descripcion: 'Árbol caído en el camino',
    tiempo: 'Hace 15 minutos'
  },
  { 
    id: 2, 
    tipo: 'QUEJA', 
    ruta: 'Camino Real', 
    descripcion: 'Señalización poco visible',
    tiempo: 'Hace 1 hora'
  },
  { 
    id: 3, 
    tipo: 'EXPERIENCIA', 
    ruta: 'Ruta de los Santos', 
    descripcion: '¡Vista increíble desde el mirador!',
    tiempo: 'Hace 2 horas'
  },
];

interface KPICardProps {
  title: string;
  value: string | number;
  icon: React.ElementType;
  trend?: string;
  alert?: boolean;
  loading?: boolean;
}

const KPICard: React.FC<KPICardProps> = ({ 
  title, 
  value, 
  icon: Icon, 
  trend, 
  alert,
  loading 
}) => {
  if (loading) {
    return (
      <Card>
        <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
          <Skeleton className="h-4 w-24" />
          <Skeleton className="h-8 w-8 rounded-full" />
        </CardHeader>
        <CardContent>
          <Skeleton className="h-8 w-16 mb-2" />
          <Skeleton className="h-3 w-20" />
        </CardContent>
      </Card>
    );
  }

  return (
    <Card className={alert ? 'border-red-500' : ''}>
      <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
        <CardTitle className="text-sm font-medium text-slate-600">
          {title}
        </CardTitle>
        <div className={`p-2 rounded-full ${alert ? 'bg-red-100' : 'bg-primary-100'}`}>
          <Icon className={`w-4 h-4 ${alert ? 'text-red-600' : 'text-primary-600'}`} />
        </div>
      </CardHeader>
      <CardContent>
        <div className="text-3xl font-bold text-slate-900">{value}</div>
        {trend && (
          <p className="text-xs text-slate-500 flex items-center mt-1">
            <TrendingUp className="w-3 h-3 mr-1" />
            {trend}
          </p>
        )}
      </CardContent>
    </Card>
  );
};

export const Dashboard: React.FC = () => {
  const [loading, setLoading] = React.useState(false);

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-slate-900">Dashboard</h1>
        <p className="text-slate-500 mt-1">
          Visión general de la actividad en Entre los Alpes y los Andes
        </p>
      </div>

      {/* KPI Cards */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <KPICard
          title="Total Turistas"
          value="1,245"
          icon={Users}
          trend="+12% vs mes anterior"
          loading={loading}
        />
        <KPICard
          title="Alertas Pendientes"
          value="15"
          icon={AlertTriangle}
          alert={true}
          loading={loading}
        />
        <KPICard
          title="Calificación Promedio"
          value="4.2"
          icon={Star}
          trend="⭐⭐⭐⭐"
          loading={loading}
        />
        <KPICard
          title="Rutas Activas"
          value="8"
          icon={Map}
          loading={loading}
        />
      </div>

      {/* Charts Section */}
      <div className="grid gap-6 lg:grid-cols-2">
        {/* Area Chart - Visitors */}
        <Card>
          <CardHeader>
            <CardTitle>Actividad de Visitantes</CardTitle>
            <CardDescription>Últimos 6 meses</CardDescription>
          </CardHeader>
          <CardContent>
            <ResponsiveContainer width="100%" height={300}>
              <AreaChart data={visitorsData}>
                <defs>
                  <linearGradient id="colorVisitantes" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#166534" stopOpacity={0.3}/>
                    <stop offset="95%" stopColor="#166534" stopOpacity={0}/>
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
                <XAxis dataKey="mes" stroke="#64748b" />
                <YAxis stroke="#64748b" />
                <Tooltip 
                  contentStyle={{ 
                    backgroundColor: '#fff', 
                    border: '1px solid #e2e8f0',
                    borderRadius: '8px'
                  }}
                />
                <Area 
                  type="monotone" 
                  dataKey="visitantes" 
                  stroke="#166534" 
                  strokeWidth={2}
                  fill="url(#colorVisitantes)" 
                />
              </AreaChart>
            </ResponsiveContainer>
          </CardContent>
        </Card>

        {/* Pie Chart - Alerts */}
        <Card>
          <CardHeader>
            <CardTitle>Distribución de Alertas</CardTitle>
            <CardDescription>Por tipo de reporte</CardDescription>
          </CardHeader>
          <CardContent>
            <ResponsiveContainer width="100%" height={300}>
              <PieChart>
                <Pie
                  data={alertasData}
                  cx="50%"
                  cy="50%"
                  labelLine={false}
                  label={renderCustomLabel}
                  outerRadius={100}
                  fill="#8884d8"
                  dataKey="cantidad"
                >
                  {alertasData.map((entry, index) => (
                    <Cell key={`cell-${index}`} fill={entry.color} />
                  ))}
                </Pie>
                <Tooltip />
                <Legend />
              </PieChart>
            </ResponsiveContainer>
          </CardContent>
        </Card>
      </div>

      {/* Recent Activity */}
      <Card>
        <CardHeader>
          <CardTitle>Última Actividad</CardTitle>
          <CardDescription>Reportes y experiencias recientes</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="space-y-4">
            {recentActivity.map((item) => (
              <div 
                key={item.id}
                className="flex items-start space-x-4 p-4 rounded-lg hover:bg-slate-50 transition-colors"
              >
                <div className="flex-shrink-0">
                  {item.tipo === 'OBSTACULO' && (
                    <div className="w-10 h-10 rounded-full bg-secondary-100 flex items-center justify-center">
                      <AlertTriangle className="w-5 h-5 text-secondary-600" />
                    </div>
                  )}
                  {item.tipo === 'QUEJA' && (
                    <div className="w-10 h-10 rounded-full bg-red-100 flex items-center justify-center">
                      <AlertTriangle className="w-5 h-5 text-red-600" />
                    </div>
                  )}
                  {item.tipo === 'EXPERIENCIA' && (
                    <div className="w-10 h-10 rounded-full bg-green-100 flex items-center justify-center">
                      <Star className="w-5 h-5 text-green-600" />
                    </div>
                  )}
                </div>
                <div className="flex-1 min-w-0">
                  <div className="flex items-center justify-between mb-1">
                    <p className="text-sm font-medium text-slate-900">
                      {item.ruta}
                    </p>
                    <Badge variant={
                      item.tipo === 'OBSTACULO' ? 'warning' :
                      item.tipo === 'QUEJA' ? 'danger' : 'success'
                    }>
                      {item.tipo}
                    </Badge>
                  </div>
                  <p className="text-sm text-slate-600">{item.descripcion}</p>
                  <p className="text-xs text-slate-400 flex items-center mt-1">
                    <Clock className="w-3 h-3 mr-1" />
                    {item.tiempo}
                  </p>
                </div>
              </div>
            ))}
          </div>
        </CardContent>
      </Card>
    </div>
  );
};

export default Dashboard;
