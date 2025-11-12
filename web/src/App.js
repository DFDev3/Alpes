import React from 'react';
import { BrowserRouter as Router, Routes, Route, Link } from 'react-router-dom';
import './App.css';

function Home() {
  return (
    <div className="page">
      <h1>🏔️ Alpes Andes</h1>
      <p>Bienvenido a la plataforma Alpes Andes</p>
      <div className="info">
        <h2>Estado del Sistema</h2>
        <ul>
          <li>✅ Frontend: Activo</li>
          <li>✅ Backend: Conectado</li>
          <li>✅ Base de Datos: MySQL</li>
        </ul>
      </div>
    </div>
  );
}

function About() {
  return (
    <div className="page">
      <h1>Acerca de</h1>
      <p>Sistema de gestión Alpes Andes</p>
      <p><strong>Tecnologías:</strong></p>
      <ul>
        <li>Frontend: React 18</li>
        <li>Backend: Django REST Framework</li>
        <li>Base de Datos: MySQL 8.0</li>
        <li>Autenticación: JWT</li>
      </ul>
    </div>
  );
}

function App() {
  return (
    <Router>
      <div className="App">
        <nav className="navbar">
          <div className="nav-brand">Alpes Andes</div>
          <div className="nav-links">
            <Link to="/">Inicio</Link>
            <Link to="/about">Acerca de</Link>
          </div>
        </nav>

        <main className="main-content">
          <Routes>
            <Route path="/" element={<Home />} />
            <Route path="/about" element={<About />} />
          </Routes>
        </main>

        <footer className="footer">
          <p>&copy; 2025 Alpes Andes. Todos los derechos reservados.</p>
        </footer>
      </div>
    </Router>
  );
}

export default App;
