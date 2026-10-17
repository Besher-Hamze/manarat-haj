import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'map_screen.dart';

class HotelDetails extends StatelessWidget {
  const HotelDetails({super.key, required this.hotel});
  final Map<String, dynamic> hotel;

  @override
  Widget build(BuildContext context) {
    final kind = '${hotel['kind'] ?? 'HOTEL'}';
    final isHotel = kind == 'HOTEL';
    final lat = double.tryParse('${hotel['latitude'] ?? ''}') ?? 21.4225;
    final lng = double.tryParse('${hotel['longitude'] ?? ''}') ?? 39.8262;
    final amenities = (hotel['amenities'] as List?) ?? [];
    final images = ((hotel['images'] as List?) ?? []).map((e) => ApiClient.instance.media(e)).where((e) => e.isNotEmpty).toList();
    return Scaffold(
      appBar: AppBar(title: Text(hotel['name'] ?? placeKindAr(kind))),
      body: ListView(
        children: [
          SizedBox(
            height: 240,
            child: images.isEmpty
                ? MediaImage(url: '', height: 240, radius: 0)
                : PageView.builder(
                    itemCount: images.length,
                    itemBuilder: (_, i) => MediaImage(url: images[i], height: 240, radius: 0),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  StatusChip(kind),
                  const SizedBox(width: 8),
                  StatusChip(hotel['city'] ?? ''),
                  const Spacer(),
                  if ('${hotel['stars']}' != '0') Text('${hotel['stars']} ★', style: const TextStyle(color: ManaratTheme.forest, fontWeight: FontWeight.w900, fontSize: 18)),
                ]),
                const SizedBox(height: 8),
                Text(hotel['name'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                Text(hotel['address'] ?? '', style: const TextStyle(color: ManaratTheme.mute)),
                const SizedBox(height: 8),
                Text(hotel['description'] ?? ''),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (isHotel) ...[
                    _info('الغرف', '${hotel['roomsCount']}'),
                    _info('المتاح', '${hotel['availableRooms']}'),
                    _info('الليلة', '${hotel['pricePerNight']} ر.س'),
                    _info('للغرفة', '${hotel['personsPerRoom']} أشخاص'),
                  ] else if (kind == 'RESTAURANT') ...[
                    if (hotel['pricePerNight'] != null) _info('من', '${hotel['pricePerNight']} ر.س'),
                  ],
                  if (hotel['distanceToHaramMeters'] != null) _info('عن الحرم', '${hotel['distanceToHaramMeters']} م'),
                ]),
                const SizedBox(height: 12),
                Wrap(spacing: 8, children: amenities.map((a) => Chip(label: Text('$a'))).toList()),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    height: 200,
                    child: mapsSupported
                        ? GoogleMap(
                            initialCameraPosition: CameraPosition(target: LatLng(lat, lng), zoom: 15),
                            markers: {Marker(markerId: const MarkerId('hotel'), position: LatLng(lat, lng), infoWindow: InfoWindow(title: hotel['name']))},
                          )
                        : ColoredBox(color: const Color(0xFFE8F0EC), child: Center(child: Text('الموقع: $lat , $lng'))),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(String k, String v) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(children: [Text(k, style: const TextStyle(color: ManaratTheme.mute, fontSize: 12)), Text(v, style: const TextStyle(fontWeight: FontWeight.w900))]),
      );
}
