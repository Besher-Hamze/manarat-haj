import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/api.dart';

bool get mapsSupported =>
    defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final places = const [
    ['المسجد الحرام', 21.4225, 39.8262],
    ['عرفات', 21.3548, 39.9838],
    ['منى', 21.4133, 39.8933],
    ['مزدلفة', 21.3881, 39.9364],
    ['المسجد النبوي', 24.4672, 39.6111],
  ];
  List hotels = [];

  @override
  void initState() {
    super.initState();
    ApiClient.instance.dio.get('/hotels').then((r) => setState(() => hotels = r.data));
  }

  @override
  Widget build(BuildContext context) {
    if (!mapsSupported) {
      return Scaffold(
        appBar: AppBar(title: const Text('خريطة المشاعر والفنادق')),
        body: ListView(
          children: [
            ...places.map((p) => ListTile(
                  leading: const Icon(Icons.place),
                  title: Text('${p[0]}'),
                  subtitle: Text('${p[1]}, ${p[2]}'),
                  onTap: () => launchUrl(Uri.parse('https://maps.google.com/?q=${p[1]},${p[2]}')),
                )),
            const Divider(),
            ...hotels.map((h) => ListTile(
                  leading: const Icon(Icons.hotel),
                  title: Text(h['name'] ?? ''),
                  subtitle: Text('${h['latitude']}, ${h['longitude']}'),
                )),
          ],
        ),
      );
    }
    final markers = <Marker>{
      for (final p in places)
        Marker(
          markerId: MarkerId('${p[0]}'),
          position: LatLng(p[1] as double, p[2] as double),
          infoWindow: InfoWindow(title: '${p[0]}'),
        ),
      for (final h in hotels)
        if (h['latitude'] != null)
          Marker(
            markerId: MarkerId(h['id']),
            position: LatLng(double.parse('${h['latitude']}'), double.parse('${h['longitude']}')),
            infoWindow: InfoWindow(title: h['name']),
          ),
    };
    return Scaffold(
      appBar: AppBar(title: const Text('خريطة المشاعر والفنادق')),
      body: GoogleMap(
        initialCameraPosition: const CameraPosition(target: LatLng(21.4225, 39.8262), zoom: 11),
        markers: markers,
      ),
    );
  }
}
