import React from 'react';
import { Outlet } from 'react-router-dom';
import Sidebar from './Sidebar';

interface AdminLayoutProps {
  userRole?: 'SUPER_ADMIN' | 'ADMIN_MUNICIPIO' | 'TURISTA';
  userName?: string;
}

export const AdminLayout: React.FC<AdminLayoutProps> = ({ userRole, userName }) => {
  return (
    <div className="flex min-h-screen bg-background">
      <Sidebar userRole={userRole} userName={userName} />
      <main className="flex-1 overflow-x-hidden">
        <div className="p-6 lg:p-8">
          <Outlet />
        </div>
      </main>
    </div>
  );
};

export default AdminLayout;
