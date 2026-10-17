import { useEffect, useState } from 'react';
import { Bar, BarChart, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts';
import api from '../api';

export default function Dashboard() {
  const [stats, setStats] = useState<any>(null);
  useEffect(() => {
    api.get('/stats').then((r) => setStats(r.data));
  }, []);
  if (!stats) return <p>جاري تحميل الإحصائيات...</p>;
  const cards = [
    ['المستخدمون', stats.users],
    ['الحجاج والمعتمرون', stats.pilgrims],
    ['المكاتب', stats.offices],
    ['بانتظار الاعتماد', stats.pendingOffices],
    ['الباقات', stats.packages],
    ['الحجوزات', stats.bookings],
    ['طلبات معلّقة', stats.pendingBookings],
    ['الإيرادات (ر.س)', stats.revenue],
  ];
  return (
    <div className="space-y-6">
      <h2 className="text-2xl font-extrabold">نظرة عامة</h2>
      <div className="grid grid-cols-4 gap-4">
        {cards.map(([k, v]) => (
          <div key={String(k)} className="card p-4">
            <div className="text-sm text-forest-500">{k}</div>
            <div className="text-2xl font-extrabold text-forest-700">{v}</div>
          </div>
        ))}
      </div>
      <div className="card p-5 h-80">
        <h3 className="font-bold mb-3">الحجوزات حسب الحالة</h3>
        <ResponsiveContainer>
          <BarChart data={stats.bookingsByStatus || []}>
            <XAxis dataKey="status" />
            <YAxis />
            <Tooltip />
            <Bar dataKey="count" fill="#0f5c4c" radius={8} />
          </BarChart>
        </ResponsiveContainer>
      </div>
      <div className="card p-5">
        <h3 className="font-bold mb-3">أحدث الحجوزات</h3>
        <table className="w-full text-sm">
          <thead>
            <tr className="text-forest-500">
              <th className="text-right p-2">العميل</th>
              <th className="text-right p-2">الباقة</th>
              <th className="text-right p-2">المبلغ</th>
              <th className="text-right p-2">الحالة</th>
            </tr>
          </thead>
          <tbody>
            {(stats.recentBookings || []).map((b: any) => (
              <tr key={b.id} className="border-t">
                <td className="p-2">{b.user?.fullName}</td>
                <td className="p-2">{b.package?.title}</td>
                <td className="p-2">{b.totalPrice}</td>
                <td className="p-2">{b.status}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
