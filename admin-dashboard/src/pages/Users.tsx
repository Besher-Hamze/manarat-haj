import { useEffect, useState } from 'react';
import api from '../api';

export default function Users() {
  const [items, setItems] = useState<any[]>([]);
  const load = () => api.get('/users').then((r) => setItems(r.data));
  useEffect(() => {
    load();
  }, []);

  async function toggle(u: any) {
    await api.patch(`/users/${u.id}/status`, { status: u.status === 'ACTIVE' ? 'SUSPENDED' : 'ACTIVE' });
    load();
  }

  return (
    <div className="space-y-4">
      <h2 className="text-2xl font-extrabold">إدارة المستخدمين</h2>
      <div className="card overflow-hidden">
        <table className="w-full text-sm">
          <thead className="bg-forest-50">
            <tr>
              <th className="p-3 text-right">الاسم</th>
              <th className="p-3 text-right">البريد</th>
              <th className="p-3 text-right">الدور</th>
              <th className="p-3 text-right">الحالة</th>
              <th className="p-3 text-right">إجراء</th>
            </tr>
          </thead>
          <tbody>
            {items.map((u) => (
              <tr key={u.id} className="border-t">
                <td className="p-3">{u.fullName}</td>
                <td className="p-3">{u.email}</td>
                <td className="p-3">{u.role}</td>
                <td className="p-3">{u.status}</td>
                <td className="p-3">
                  <button className="btn-ghost" onClick={() => toggle(u)}>
                    {u.status === 'ACTIVE' ? 'إيقاف المخالف' : 'إعادة التفعيل'}
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
