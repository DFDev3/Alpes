import React, { useState, useContext } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { 
  LayoutDashboard, 
  Map, 
  AlertTriangle, 
  MessageSquare, 
  Users, 
  FileText,
  Menu,
  X,
  LogOut,
  ChevronLeft,
  MapPin
} from 'lucide-react';
import { cn } from '@/lib/utils';
import { clearAuth } from '@/services/authService';
import { AuthContext } from '@/App';

interface SidebarProps {
  userRole?: 'SUPER_ADMIN' | 'ADMIN_MUNICIPIO' | 'TURISTA';
  userName?: string;
}

const navigationItems = [
  { name: 'Dashboard', icon: LayoutDashboard, path: '/dashboard', roles: ['SUPER_ADMIN', 'ADMIN_MUNICIPIO'] },
  { name: 'Rutas', icon: Map, path: '/rutas', roles: ['SUPER_ADMIN', 'ADMIN_MUNICIPIO'] },
  { name: 'Municipios', icon: MapPin, path: '/municipios', roles: ['SUPER_ADMIN', 'ADMIN_MUNICIPIO'] },
  { name: 'Alertas', icon: AlertTriangle, path: '/alertas', roles: ['SUPER_ADMIN', 'ADMIN_MUNICIPIO'] },
  { name: 'Experiencias', icon: MessageSquare, path: '/experiencias', roles: ['SUPER_ADMIN', 'ADMIN_MUNICIPIO'] },
  { name: 'Usuarios', icon: Users, path: '/usuarios', roles: ['SUPER_ADMIN'] },
  { name: 'Reportes', icon: FileText, path: '/reportes', roles: ['SUPER_ADMIN', 'ADMIN_MUNICIPIO'] },
];

export const Sidebar: React.FC<SidebarProps> = ({ 
  userRole = 'ADMIN_MUNICIPIO', 
  userName = 'Admin Usuario' 
}) => {
  const [collapsed, setCollapsed] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);
  const location = useLocation();
  const navigate = useNavigate();
  const { setIsAuthenticated } = useContext(AuthContext);

  const filteredNav = navigationItems.filter(item => 
    item.roles.includes(userRole)
  );

  const handleLogout = () => {
    clearAuth();
    setIsAuthenticated(false);
    navigate('/login');
  };

  const SidebarContent = () => (
    <div className="flex flex-col h-full bg-primary-800 text-white">
      {/* Header */}
      <div className="p-6 border-b border-primary-700">
        <div className="flex items-center justify-between">
          {!collapsed && (
            <div className="flex items-center space-x-3">
              <div className="w-10 h-10 bg-primary-600 rounded-lg flex items-center justify-center">
                <Map className="w-6 h-6" />
              </div>
              <div>
                <h1 className="font-bold text-lg">Alpes Andes</h1>
                <p className="text-xs text-primary-300">Admin Panel</p>
              </div>
            </div>
          )}
          <button
            onClick={() => setCollapsed(!collapsed)}
            className="hidden lg:block p-2 hover:bg-primary-700 rounded-lg transition-colors"
          >
            <ChevronLeft className={cn(
              "w-5 h-5 transition-transform",
              collapsed && "rotate-180"
            )} />
          </button>
        </div>
      </div>

      {/* User Info */}
      <div className="p-4 border-b border-primary-700">
        <div className="flex items-center space-x-3">
          <div className="w-10 h-10 bg-primary-600 rounded-full flex items-center justify-center">
            <span className="text-sm font-semibold">
              {userName.split(' ').map(n => n[0]).join('')}
            </span>
          </div>
          {!collapsed && (
            <div className="flex-1 min-w-0">
              <p className="text-sm font-medium truncate">{userName}</p>
              <p className="text-xs text-primary-300">
                {userRole === 'SUPER_ADMIN' ? 'Super Administrador' : userRole === 'ADMIN_MUNICIPIO' ? 'Admin Municipio' : 'Turista'}
              </p>
            </div>
          )}
        </div>
      </div>

      {/* Navigation */}
      <nav className="flex-1 p-4 space-y-2 overflow-y-auto">
        {filteredNav.map((item) => {
          const Icon = item.icon;
          const isActive = location.pathname === item.path;
          
          return (
            <Link
              key={item.path}
              to={item.path}
              className={cn(
                "flex items-center space-x-3 px-4 py-3 rounded-lg transition-colors",
                isActive 
                  ? "bg-primary-600 text-white" 
                  : "text-primary-100 hover:bg-primary-700",
                collapsed && "justify-center"
              )}
              onClick={() => setMobileOpen(false)}
            >
              <Icon className="w-5 h-5 flex-shrink-0" />
              {!collapsed && (
                <span className="font-medium">{item.name}</span>
              )}
            </Link>
          );
        })}
      </nav>

      {/* Logout */}
      <div className="p-4 border-t border-primary-700">
        <button
          onClick={handleLogout}
          className={cn(
            "flex items-center space-x-3 px-4 py-3 w-full rounded-lg transition-colors text-primary-100 hover:bg-primary-700",
            collapsed && "justify-center"
          )}
        >
          <LogOut className="w-5 h-5 flex-shrink-0" />
          {!collapsed && <span className="font-medium">Cerrar Sesión</span>}
        </button>
      </div>
    </div>
  );

  return (
    <>
      {/* Mobile Menu Button */}
      <button
        onClick={() => setMobileOpen(!mobileOpen)}
        className="lg:hidden fixed top-4 left-4 z-50 p-2 bg-primary-800 text-white rounded-lg shadow-lg"
      >
        {mobileOpen ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
      </button>

      {/* Mobile Sidebar */}
      {mobileOpen && (
        <div className="lg:hidden fixed inset-0 z-40">
          <div className="absolute inset-0 bg-black/50" onClick={() => setMobileOpen(false)} />
          <div className="absolute left-0 top-0 bottom-0 w-64 shadow-xl">
            <SidebarContent />
          </div>
        </div>
      )}

      {/* Desktop Sidebar */}
      <div className={cn(
        "hidden lg:block h-screen sticky top-0 transition-all duration-300",
        collapsed ? "w-20" : "w-64"
      )}>
        <SidebarContent />
      </div>
    </>
  );
};

export default Sidebar;
