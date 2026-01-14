import React, { useState, useEffect } from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate, useNavigate } from 'react-router-dom';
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
import Login from './pages/Login';

// Auth
import { isAuthenticated, getStoredUser } from './services/authService';

// Auth Context
export const AuthContext = React.createContext<{
  isAuthenticated: boolean;
  setIsAuthenticated: (value: boolean) => void;
}>({
  isAuthenticated: false,
  setIsAuthenticated: () => {},
});

// Protected Route Component
const ProtectedRoute: React.FC<{ children: React.ReactElement }> = ({ children }) => {
  const authenticated = isAuthenticated();
  
  if (!authenticated) {
    return <Navigate to="/login" replace />;
  }

  return children;
};

const App: React.FC = () => {
  const [authenticated, setAuthenticated] = useState(isAuthenticated());
  const user = getStoredUser();

  const userRole = user?.role || 'SUPER_ADMIN';
  const userName = user?.nombre || 'Usuario';

  return (
    <AuthContext.Provider value={{ isAuthenticated: authenticated, setIsAuthenticated: setAuthenticated }}>
      <Router>
      <Routes>
        {/* Public Routes */}
        <Route path="/login" element={
          authenticated ? <Navigate to="/dashboard" replace /> : <Login />
        } />

        {/* Redirect root to dashboard */}
        <Route path="/" element={<Navigate to="/dashboard" replace />} />
        
        {/* Protected Admin Routes */}
        <Route element={
          <ProtectedRoute>
            <AdminLayout userRole={userRole} userName={userName} />
          </ProtectedRoute>
        }>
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
    </AuthContext.Provider>
  );
};

export default App;
