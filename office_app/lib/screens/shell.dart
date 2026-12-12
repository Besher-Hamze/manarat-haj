import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/server_host_field.dart';
import '../widgets/ui.dart';
import 'packages_screen.dart';
import 'hotels_screen.dart';
import 'flights_screen.dart';
import 'bookings_screen.dart';
import 'messages_screen.dart';
import 'reviews_screen.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final office = context.watch<Session>().office;
    final pending = office != null && office['status'] != 'APPROVED';
    final pages = const [PackagesScreen(), HotelsScreen(), FlightsScreen(), BookingsScreen(), MessagesScreen(), ReviewsScreen()];
    return Scaffold(
      appBar: AppBar(
        title: Text(office?['name'] ?? 'المكتب'),
        actions: [
          IconButton(
            tooltip: 'عنوان الخادم',
            onPressed: () => showModalBottomSheet(
              context: context,
              showDragHandle: true,
              builder: (_) => const Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 24), child: ServerHostField()),
            ),
            icon: const Icon(Icons.dns_outlined),
          ),
          IconButton(onPressed: () => context.read<Session>().logout(), icon: const Icon(Icons.logout)),
        ],
      ),
      body: pending
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.hourglass_top_rounded, size: 56, color: ManaratTheme.forest),
                  const SizedBox(height: 12),
                  StatusChip('${office['status']}'),
                  const SizedBox(height: 12),
                  const Text('بعد اعتماد الإدارة يمكنك إدارة الباقات والفنادق وصور الأماكن والحجوزات.', textAlign: TextAlign.center),
                ]),
              ),
            )
          : pages[index],
      bottomNavigationBar: pending
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (i) => setState(() => index = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'الباقات'),
                NavigationDestination(icon: Icon(Icons.place_outlined), label: 'أماكن'),
                NavigationDestination(icon: Icon(Icons.flight_outlined), label: 'رحلات'),
                NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'حجوزات'),
                NavigationDestination(icon: Icon(Icons.support_agent_outlined), selectedIcon: Icon(Icons.support_agent), label: 'العملاء'),
                NavigationDestination(icon: Icon(Icons.star_outline_rounded), selectedIcon: Icon(Icons.star_rounded), label: 'التقييمات'),
              ],
            ),
    );
  }
}
