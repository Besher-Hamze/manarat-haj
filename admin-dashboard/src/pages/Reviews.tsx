import { useEffect, useMemo, useState } from 'react';
import { Star } from 'lucide-react';
import api from '../api';

function Stars({ value }: { value: number }) {
  return (
    <span className="inline-flex gap-0.5" aria-label={`${value} من 5`}>
      {[1, 2, 3, 4, 5].map((n) => (
        <Star key={n} size={16} className={n <= value ? 'fill-amber-400 text-amber-400' : 'text-gray-300'} />
      ))}
    </span>
  );
}

export default function Reviews() {
  const [items, setItems] = useState<any[]>([]);
  const [office, setOffice] = useState('');
  const load = () => api.get('/reviews').then((r) => setItems(r.data));
  useEffect(() => {
    load();
  }, []);

  const offices = useMemo(
    () => Array.from(new Map(items.map((r) => [r.officeId, r.officeName])).entries()),
    [items],
  );
  const shown = office ? items.filter((r) => r.officeId === office) : items;

  async function remove(id: string) {
    if (!confirm('حذف هذا التقييم نهائياً؟')) return;
    await api.delete(`/reviews/${id}`);
    load();
  }

  return (
    <div className="space-y-4">
      <div className="flex items-center justify-between gap-4">
        <h2 className="text-2xl font-extrabold">تقييمات المكاتب</h2>
        <select className="input max-w-xs" value={office} onChange={(e) => setOffice(e.target.value)}>
          <option value="">كل المكاتب ({items.length})</option>
          {offices.map(([id, name]) => (
            <option key={id} value={id}>{name}</option>
          ))}
        </select>
      </div>
      {shown.length === 0 && <div className="card p-8 text-center text-forest-500">لا توجد تقييمات بعد</div>}
      <div className="space-y-3">
        {shown.map((r) => (
          <div key={r.id} className="card p-5 flex justify-between gap-4">
            <div className="space-y-1">
              <div className="flex items-center gap-3">
                <Stars value={r.rating} />
                <span className="font-bold">{r.userName}</span>
                <span className="text-sm text-forest-500">← {r.officeName}</span>
              </div>
              <div className="text-xs text-forest-500">{new Date(r.createdAt).toLocaleDateString('ar')}</div>
              {r.comment && <p className="text-sm mt-1">{r.comment}</p>}
              {r.reply && <p className="text-sm mt-2 bg-forest-50 rounded-lg p-2">ردّ المكتب: {r.reply}</p>}
            </div>
            <button className="btn-ghost self-start" onClick={() => remove(r.id)}>حذف</button>
          </div>
        ))}
      </div>
    </div>
  );
}
