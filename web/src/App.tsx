import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import './App.css';

// Layout
import AdminLayout from './components/layout/AdminLayout';

// Pages
import Dashboard from './pages/Dashboard';
import Rutas from './pages/Rutas';
import Municipios from './pages/Municipios';
import Alertas from './pages/Alertas';
import Experiencias from './pages/Experiencias';
import Usuarios from './pages/Usuarios';
import Reportes from './pages/Reportes';

const App: React.FC = () => {
  // Mock user data - en producción esto vendría del estado de autenticación
  const userRole: 'SUPER_ADMIN' | 'ADMIN_LOCAL' = 'SUPER_ADMIN';
  const userName = 'Super Admin';

  return (
    <Router>
      <Routes>
        {/* Redirect root to dashboard */}
        <Route path="/" element={<Navigate to="/dashboard" replace />} />
        
        {/* Admin Routes */}
        <Route element={<AdminLayout userRole={userRole} userName={userName} />}>
          <Route path="/dashboard" element={<Dashboard />} />
          <Route path="/rutas" element={<Rutas />} />
          <Route path="/municipios" element={<Municipios />} />
          <Route path="/alertas" element={<Alertas />} />
          <Route path="/experiencias" element={<Experiencias />} />
          <Route path="/usuarios" element={<Usuarios />} />
          <Route path="/reportes" element={<Reportes />} />
        </Route>

        {/* 404 - Catch all */}
        <Route path="*" element={<Navigate to="/dashboard" replace />} />
      </Routes>
    </Router>
  );
};

export default App;
