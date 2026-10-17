import { FormEvent, useEffect, useState } from 'react';
import api from '../api';

export default function ContentPage() {
  const [items, setItems] = useState<any[]>([]);
  const [form, setForm] = useState({
    key: '',
    titleAr: '',
    titleEn: '',
    bodyAr: '',
    bodyEn: '',
    type: 'PAGE',
  });
  const load = () => api.get('/content/all').then((r) => setItems(r.data));
  useEffect(() => {
    load();
  }, []);

  async function create(e: FormEvent) {
    e.preventDefault();
    await api.post('/content', form);
    load();
  }

  return (
    <div className="space-y-4">
      <h2 className="text-2xl font-extrabold">إدارة المحتوى</h2>
      <form onSubmit={create} className="card p-5 grid gap-3">
        <div className="grid grid-cols-2 gap-3">
          <input className="input" placeholder="المفتاح key" value={form.key} onChange={(e) => setForm({ ...form, key: e.target.value })} />
          <select className="input" value={form.type} onChange={(e) => setForm({ ...form, type: e.target.value })}>
            <option value="PAGE">صفحة</option>
            <option value="FAQ">سؤال شائع</option>
            <option value="ANNOUNCEMENT">إعلان</option>
          </select>
          <input className="input" placeholder="العنوان عربي" value={form.titleAr} onChange={(e) => setForm({ ...form, titleAr: e.target.value })} />
          <input className="input" placeholder="العنوان إنجليزي" value={form.titleEn} onChange={(e) => setForm({ ...form, titleEn: e.target.value })} />
        </div>
        <textarea className="input min-h-24" placeholder="المحتوى عربي" value={form.bodyAr} onChange={(e) => setForm({ ...form, bodyAr: e.target.value })} />
        <textarea className="input min-h-24" placeholder="المحتوى إنجليزي" value={form.bodyEn} onChange={(e) => setForm({ ...form, bodyEn: e.target.value })} />
        <button className="btn-primary w-fit">حفظ المحتوى</button>
      </form>
      {items.map((c) => (
        <div key={c.id} className="card p-4">
          <div className="font-bold">{c.titleAr}</div>
          <p className="text-sm text-forest-500">{c.key} — {c.type}</p>
          <p className="mt-2">{c.bodyAr}</p>
        </div>
      ))}
    </div>
  );
}
