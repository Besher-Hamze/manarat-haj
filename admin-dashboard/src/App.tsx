import { Navigate, Route, Routes, useLocation } from 'react-router-dom';
import { useAuth } from './auth';
import Layout from './Layout';
import Login from './pages/Login';
import Dashboard from './pages/Dashboard';
import Offices from './pages/Offices';
import Users from './pages/Users';
import Categories from './pages/Categories';
import ContentPage from './pages/Content';
import Monitor from './pages/Monitor';
import Reviews from './pages/Reviews';

function Guard({ children }: { children: React.ReactNode }) {
  const { user, loading } = useAuth();
  const loc = useLocation();
  if (loading) return <div className="p-10 text-center">جاري التحميل...</div>;
  if (!user) return <Navigate to="/login" state={{ from: loc }} replace />;
  return <>{children}</>;
}

export default function App() {
  return (
    <Routes>
      <Route path="/login" element={<Login />} />
      <Route
        path="/"
        element={
          <Guard>
            <Layout />
          </Guard>
        }
      >
        <Route index element={<Dashboard />} />
        <Route path="offices" element={<Offices />} />
        <Route path="users" element={<Users />} />
        <Route path="categories" element={<Categories />} />
        <Route path="content" element={<ContentPage />} />
        <Route path="reviews" element={<Reviews />} />
        <Route path="monitor" element={<Monitor />} />
      </Route>
    </Routes>
  );
}
