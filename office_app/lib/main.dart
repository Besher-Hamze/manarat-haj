import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/session.dart';
import 'core/theme.dart';
import 'screens/auth_screen.dart';
import 'screens/shell.dart';
import 'widgets/ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ChangeNotifierProvider(create: (_) => Session()..boot(), child: const OfficeApp()));
}

class OfficeApp extends StatelessWidget {
  const OfficeApp({super.key});
  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    return MaterialApp(
      title: 'منارة — المكاتب',
      debugShowCheckedModeBanner: false,
      theme: ManaratTheme.light(),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox()),
      home: session.loading
          ? const Scaffold(body: FullLoader(message: 'جاري تجهيز لوحة المكتب...'))
          : session.user == null
              ? const AuthScreen()
              : const Shell(),
    );
  }
}
