import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/server_host_field.dart';
import '../widgets/ui.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController(text: 'user@manarat.com');
  final password = TextEditingController(text: 'Admin@123');
  final name = TextEditingController();
  final phone = TextEditingController();
  bool register = false;
  String? error;
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF041C18), ManaratTheme.forestDark, ManaratTheme.forest],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 30, offset: const Offset(0, 12))],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFD1FAE5),
                      ),
                      child: const Icon(Icons.mosque, color: ManaratTheme.forestDark, size: 38),
                    ),
                    const SizedBox(height: 12),
                    const Text('منارة', style: TextStyle(color: ManaratTheme.forest, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 16)),
                    const Text('الحج والعمرة', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: ManaratTheme.ink)),
                    Text(
                      register ? 'أنشئ حسابك وابدأ رحلتك' : 'مرحباً بك في منصة الحجاج والمعتمرين',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: ManaratTheme.mute),
                    ),
                    const SizedBox(height: 18),
                    if (register) ...[
                      TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم الكامل', prefixIcon: Icon(Icons.person_outline))),
                      const SizedBox(height: 10),
                      TextField(controller: phone, decoration: const InputDecoration(labelText: 'الجوال', prefixIcon: Icon(Icons.phone_outlined))),
                      const SizedBox(height: 10),
                    ],
                    TextField(controller: email, decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.mail_outline))),
                    const SizedBox(height: 10),
                    TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور', prefixIcon: Icon(Icons.lock_outline))),
                    const SizedBox(height: 14),
                    const ServerHostField(),
                    if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: const TextStyle(color: Color(0xFFB91C1C), fontWeight: FontWeight.w700))),
                    const SizedBox(height: 16),
                    BusyButton(label: register ? 'إنشاء الحساب' : 'دخول', busy: busy, onPressed: _submit, icon: Icons.login_rounded),
                    TextButton(
                      onPressed: () => setState(() => register = !register),
                      child: Text(register ? 'لديك حساب؟ سجل الدخول' : 'حساب جديد'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final session = context.read<Session>();
      if (register) {
        await session.register({'email': email.text, 'password': password.text, 'fullName': name.text, 'phone': phone.text});
      } else {
        await session.login(email.text, password.text);
      }
    } catch (_) {
      setState(() => error = 'تعذر إتمام العملية. تحقق من الـ IP والبيانات.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}
