import { NavLink, Outlet } from 'react-router-dom';
import { useAuth } from './auth';
import { Building2, FolderTree, Gauge, LayoutDashboard, LogOut, Newspaper, Star, Users } from 'lucide-react';

const links = [
  { to: '/', label: 'لوحة المعلومات', icon: LayoutDashboard },
  { to: '/offices', label: 'المكاتب', icon: Building2 },
  { to: '/reviews', label: 'التقييمات', icon: Star },
  { to: '/users', label: 'المستخدمون', icon: Users },
  { to: '/categories', label: 'التصنيفات', icon: FolderTree },
  { to: '/content', label: 'المحتوى', icon: Newspaper },
  { to: '/monitor', label: 'مراقبة النظام', icon: Gauge },
];

export default function Layout() {
  const { user, logout } = useAuth();
  return (
    <div className="min-h-screen grid grid-cols-[260px_1fr] bg-[#F3F6F5] text-[#111827]">
      <aside className="bg-[#083D33] text-white p-5 flex flex-col">
        <div className="mb-8">
          <div className="text-[#F3D27A] text-sm font-bold">منارة</div>
          <h1 className="text-xl font-extrabold">الحج والعمرة</h1>
          <p className="text-white/70 text-xs mt-1">لوحة تحكم الإدارة</p>
        </div>
        <nav className="flex-1 space-y-1">
          {links.map((l) => (
            <NavLink
              key={l.to}
              to={l.to}
              end={l.to === '/'}
              className={({ isActive }) =>
                `flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm ${
                  isActive ? 'bg-white text-[#083D33] font-bold' : 'text-white/85 hover:bg-white/10'
                }`
              }
            >
              <l.icon size={18} />
              {l.label}
            </NavLink>
          ))}
        </nav>
        <button onClick={logout} className="flex items-center gap-2 text-sm text-white/80 hover:text-white">
          <LogOut size={16} /> تسجيل الخروج
        </button>
        <div className="mt-3 text-xs text-white/70">{user?.fullName}</div>
      </aside>
      <main className="p-8">
        <Outlet />
      </main>
    </div>
  );
}
