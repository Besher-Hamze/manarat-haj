import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'flight_form.dart';

class FlightsScreen extends StatefulWidget {
  const FlightsScreen({super.key});
  @override
  State<FlightsScreen> createState() => _FlightsScreenState();
}

class _FlightsScreenState extends State<FlightsScreen> {
  List items = [];
  bool loading = true;

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final res = await ApiClient.instance.dio.get('/flights/mine');
      setState(() => items = res.data);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FlightForm())).then((_) => load()),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('رحلة جديدة', style: TextStyle(color: Colors.white)),
      ),
      body: loading
          ? const FullLoader(message: 'جاري تحميل الرحلات...')
          : items.isEmpty
              ? const EmptyView(title: 'لا توجد رحلات', icon: Icons.flight_outlined)
              : RefreshIndicator(
                  onRefresh: load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    itemCount: items.length,
                    itemBuilder: (c, i) {
                      final f = items[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFD1FAE5),
                            child: Icon(Icons.flight_takeoff, color: ManaratTheme.forest),
                          ),
                          title: Text('${f['airline']} ${f['flightNumber']}', style: const TextStyle(fontWeight: FontWeight.w800, color: ManaratTheme.ink)),
                          subtitle: Text('${f['departureAirport']} → ${f['arrivalAirport']}', style: const TextStyle(color: ManaratTheme.mute)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Color(0xFFB91C1C)),
                            onPressed: () async {
                              await ApiClient.instance.dio.delete('/flights/${f['id']}');
                              load();
                            },
                          ),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FlightForm(existing: Map<String, dynamic>.from(f)))).then((_) => load()),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
