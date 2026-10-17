import { FormEvent, useEffect, useState } from 'react';
import api from '../api';

export default function Categories() {
  const [items, setItems] = useState<any[]>([]);
  const [form, setForm] = useState({ nameAr: '', nameEn: '', slug: '', type: 'UMRAH', description: '' });
  const load = () => api.get('/categories').then((r) => setItems(r.data));
  useEffect(() => {
    load();
  }, []);

  async function create(e: FormEvent) {
    e.preventDefault();
    await api.post('/categories', form);
    setForm({ nameAr: '', nameEn: '', slug: '', type: 'UMRAH', description: '' });
    load();
  }

  return (
    <div className="space-y-4">
      <h2 className="text-2xl font-extrabold">التصنيفات</h2>
      <form onSubmit={create} className="card p-5 grid grid-cols-2 gap-3">
        <input className="input" placeholder="الاسم عربي" value={form.nameAr} onChange={(e) => setForm({ ...form, nameAr: e.target.value })} />
        <input className="input" placeholder="الاسم إنجليزي" value={form.nameEn} onChange={(e) => setForm({ ...form, nameEn: e.target.value })} />
        <input className="input" placeholder="slug" value={form.slug} onChange={(e) => setForm({ ...form, slug: e.target.value })} />
        <select className="input" value={form.type} onChange={(e) => setForm({ ...form, type: e.target.value })}>
          <option value="HAJJ">حج</option>
          <option value="UMRAH">عمرة</option>
        </select>
        <input className="input col-span-2" placeholder="الوصف" value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} />
        <button className="btn-primary">إضافة تصنيف</button>
      </form>
      <div className="grid gap-3">
        {items.map((c) => (
          <div key={c.id} className="card p-4 flex justify-between">
            <div>
              <div className="font-bold">{c.nameAr} / {c.nameEn}</div>
              <div className="text-sm text-forest-500">{c.type} — {c.slug}</div>
            </div>
            <button className="btn-ghost" onClick={async () => { await api.delete(`/categories/${c.id}`); load(); }}>حذف</button>
          </div>
        ))}
      </div>
    </div>
  );
}
