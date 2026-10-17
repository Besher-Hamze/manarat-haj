import { FormEvent, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../auth';

export default function Login() {
  const { login, user } = useAuth();
  const nav = useNavigate();
  const [email, setEmail] = useState('admin@manarat.com');
  const [password, setPassword] = useState('Admin@123');
  const [error, setError] = useState('');
  if (user) {
    nav('/');
  }

  async function onSubmit(e: FormEvent) {
    e.preventDefault();
    setError('');
    try {
      await login(email, password);
      nav('/');
    } catch (err: unknown) {
      setError(err instanceof Error ? err.message : 'تعذر تسجيل الدخول');
    }
  }

  return (
    <div className="min-h-screen grid place-items-center bg-[linear-gradient(180deg,#041C18_0%,#083D33_45%,#0F5C4C_100%)]">
      <form onSubmit={onSubmit} className="w-[420px] rounded-3xl bg-white p-8 space-y-4 shadow-2xl">
        <div>
          <div className="text-[#0F5C4C] font-bold">منارة الحج والعمرة</div>
          <h1 className="text-2xl font-extrabold text-[#111827]">دخول المدير</h1>
        </div>
        <input className="input" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="البريد" />
        <input className="input" type="password" value={password} onChange={(e) => setPassword(e.target.value)} placeholder="كلمة المرور" />
        {error && <p className="text-red-700 text-sm font-semibold">{error}</p>}
        <button className="btn-primary w-full">دخول</button>
        <p className="text-xs text-[#4B5563]">الحساب التجريبي: admin@manarat.com / Admin@123</p>
      </form>
    </div>
  );
}
