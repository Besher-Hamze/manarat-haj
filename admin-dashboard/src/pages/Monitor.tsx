import { useEffect, useState } from 'react';
import api from '../api';

export default function Monitor() {
  const [stats, setStats] = useState<any>(null);
  const [ai, setAi] = useState<any>(null);
  useEffect(() => {
    api.get('/stats').then((r) => setStats(r.data));
    fetch((import.meta.env.VITE_AI_URL || 'http://localhost:8000') + '/health')
      .then((r) => r.json())
      .then(setAi)
      .catch(() => setAi({ status: 'down' }));
  }, []);
  return (
    <div className="space-y-4">
      <h2 className="text-2xl font-extrabold">مراقبة النظام</h2>
      <div className="grid grid-cols-3 gap-4">
        <div className="card p-5">
          <div className="text-sm text-forest-500">واجهة البرمجة</div>
          <div className="text-xl font-bold text-emerald-700">{stats?.health?.api || '...'}</div>
        </div>
        <div className="card p-5">
          <div className="text-sm text-forest-500">قاعدة البيانات</div>
          <div className="text-xl font-bold text-emerald-700">{stats?.health?.database || '...'}</div>
        </div>
        <div className="card p-5">
          <div className="text-sm text-forest-500">المساعد الذكي</div>
          <div className="text-xl font-bold">{ai?.status === 'ok' ? `يعمل — ${ai.docs} مقطع` : 'غير متصل'}</div>
        </div>
      </div>
      <p className="text-sm text-forest-500">آخر تحديث: {stats?.health?.time}</p>
    </div>
  );
}
