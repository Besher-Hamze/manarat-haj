import { useEffect, useState } from 'react';
import api from '../api';

const labels: Record<string, string> = {
  PENDING: 'بانتظار المراجعة',
  APPROVED: 'معتمد',
  REJECTED: 'مرفوض',
  SUSPENDED: 'موقوف',
};

export default function Offices() {
  const [items, setItems] = useState<any[]>([]);
  const [reason, setReason] = useState('');
  const load = () => api.get('/offices').then((r) => setItems(r.data));
  useEffect(() => {
    load();
  }, []);

  async function review(id: string, status: string) {
    await api.patch(`/offices/${id}/review`, { status, reason });
    setReason('');
    load();
  }

  return (
    <div className="space-y-4">
      <h2 className="text-2xl font-extrabold">إدارة المكاتب</h2>
      <input className="input max-w-md" placeholder="سبب الرفض أو الملاحظة (اختياري)" value={reason} onChange={(e) => setReason(e.target.value)} />
      <div className="space-y-3">
        {items.map((o) => (
          <div key={o.id} className="card p-5 flex justify-between gap-4">
            <div>
              <h3 className="font-bold text-lg">{o.name}</h3>
              <p className="text-sm text-forest-500">
                {o.city} — {o.licenseNumber} — {o.email}
              </p>
              <p className="text-sm mt-1">{o.description}</p>
              <span className="badge mt-2 bg-forest-50">{labels[o.status] || o.status}</span>
            </div>
            <div className="flex flex-col gap-2 min-w-40">
              <button className="btn-primary" onClick={() => review(o.id, 'APPROVED')}>قبول</button>
              <button className="btn-ghost" onClick={() => review(o.id, 'REJECTED')}>رفض</button>
              <button className="btn-gold" onClick={() => review(o.id, o.status === 'SUSPENDED' ? 'APPROVED' : 'SUSPENDED')}>
                {o.status === 'SUSPENDED' ? 'تفعيل' : 'إيقاف'}
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
