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
  bool register = false;
  String? error;
  bool busy = false;
  final email = TextEditingController(text: 'office@manarat.com');
  final password = TextEditingController(text: 'Admin@123');
  final fullName = TextEditingController();
  final phone = TextEditingController();
  final officeName = TextEditingController();
  final cr = TextEditingController();
  final license = TextEditingController();
  final city = TextEditingController();
  final address = TextEditingController();
  final description = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF041C18), ManaratTheme.forestDark, ManaratTheme.forest], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 24, offset: const Offset(0, 10))],
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 34,
                    backgroundColor: Color(0xFFD1FAE5),
                    child: Icon(Icons.apartment_rounded, size: 36, color: ManaratTheme.forest),
                  ),
                  const SizedBox(height: 10),
                  const Text('منارة المكاتب', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: ManaratTheme.ink)),
                  const Text('لوحة إدارة الباقات والفنادق والحجوزات', style: TextStyle(color: ManaratTheme.mute)),
                  const SizedBox(height: 16),
                  if (register) ...[
                    TextField(controller: fullName, decoration: const InputDecoration(labelText: 'اسم المسؤول')),
                    const SizedBox(height: 8),
                    TextField(controller: officeName, decoration: const InputDecoration(labelText: 'اسم المكتب')),
                    const SizedBox(height: 8),
                    TextField(controller: phone, decoration: const InputDecoration(labelText: 'الجوال')),
                    const SizedBox(height: 8),
                    TextField(controller: cr, decoration: const InputDecoration(labelText: 'السجل التجاري')),
                    const SizedBox(height: 8),
                    TextField(controller: license, decoration: const InputDecoration(labelText: 'رقم الترخيص')),
                    const SizedBox(height: 8),
                    TextField(controller: city, decoration: const InputDecoration(labelText: 'المدينة')),
                    const SizedBox(height: 8),
                    TextField(controller: address, decoration: const InputDecoration(labelText: 'العنوان')),
                    const SizedBox(height: 8),
                    TextField(controller: description, decoration: const InputDecoration(labelText: 'نبذة')),
                    const SizedBox(height: 8),
                  ],
                  TextField(controller: email, decoration: const InputDecoration(labelText: 'البريد')),
                  const SizedBox(height: 8),
                  TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور')),
                  const SizedBox(height: 12),
                  const ServerHostField(),
                  if (error != null) Text(error!, style: const TextStyle(color: Color(0xFFB91C1C), fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  BusyButton(label: register ? 'إرسال طلب الانضمام' : 'دخول المكتب', busy: busy, onPressed: _submit),
                  TextButton(onPressed: () => setState(() => register = !register), child: Text(register ? 'لديك حساب؟' : 'تسجيل مكتب جديد')),
                ],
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
      final s = context.read<Session>();
      if (register) {
        await s.registerOffice({
          'email': email.text,
          'password': password.text,
          'fullName': fullName.text,
          'phone': phone.text,
          'officeName': officeName.text,
          'commercialRegister': cr.text,
          'licenseNumber': license.text,
          'city': city.text,
          'address': address.text,
          'description': description.text,
        });
      } else {
        await s.login(email.text, password.text);
      }
    } catch (e) {
      setState(() => error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}
