import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../core/models.dart';
import '../../core/providers.dart';
import '../widgets/status_chip.dart';

class MonitoringScreen extends ConsumerStatefulWidget {
  const MonitoringScreen({super.key});
  @override
  ConsumerState<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends ConsumerState<MonitoringScreen> {
  final _controller = Completer<GoogleMapController>();

  @override
  Widget build(BuildContext context) {
    final vests = ref.watch(vestsMapProvider).values.toList();
    final markers = <Marker>{};
    for (final v in vests) {
      markers.add(Marker(
        markerId: MarkerId(v.id),
        position: LatLng(v.lat, v.lng),
        infoWindow: InfoWindow(title: v.id, snippet: '${v.bpm} BPM | ${v.tempC}°C'),
        icon: BitmapDescriptor.defaultMarkerWithHue(_hueFor(v.status)),
        onTap: () => ref.read(selectedVestIdProvider.notifier).state = v.id,
      ));
    }

    final total = vests.length;
    final sos = vests.where((e) => e.status == VestStatus.sos).length;
    final offline = vests.where((e) => e.status == VestStatus.disconnected).length;

    return Column(children: [
      Expanded(
        child: Stack(children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(target: LatLng(7.092, 125.612), zoom: 13),
            onMapCreated: (c) => _controller.complete(c),
            markers: markers,
            myLocationButtonEnabled: false,
          ),
          Positioned(left: 12, top: 12, right: 12, child: _Legend()),
        ]),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: Theme.of(context).cardColor),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
          _SummaryBox(icon: Icons.check_circle, color: Colors.lightBlueAccent, label: 'Active'),
          _SummaryBox(icon: Icons.warning_amber_rounded, color: Colors.redAccent, label: 'SOS Today'),
          _SummaryBox(icon: Icons.wifi_off, color: Colors.grey, label: 'Offline'),
        ]),
      ),
    ]);
  }

  double _hueFor(VestStatus s) {
    switch (s) {
      case VestStatus.normal:
        return BitmapDescriptor.hueGreen;
      case VestStatus.lowBattery:
        return BitmapDescriptor.hueYellow;
      case VestStatus.sos:
        return BitmapDescriptor.hueRed;
      case VestStatus.disconnected:
        return BitmapDescriptor.hueAzure;
    }
  }
}

class _Legend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 8, children: const [
      StatusChip(label: 'Normal', color: Color(0xFF4CAF50)),
      StatusChip(label: 'Low Battery', color: Color(0xFFFFC107)),
      StatusChip(label: 'SOS', color: Color(0xFFE53935)),
      StatusChip(label: 'Disconnected', color: Color(0xFFB0BEC5)),
    ]);
  }
}

class _SummaryBox extends ConsumerWidget {
  const _SummaryBox({required this.icon, required this.color, required this.label});
  final IconData icon; final Color color; final String label;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vests = ref.watch(vestsMapProvider).values.toList();
    int value = 0;
    switch (label) {
      case 'Active': value = vests.length; break;
      case 'SOS Today': value = vests.where((e) => e.status == VestStatus.sos).length; break;
      case 'Offline': value = vests.where((e) => e.status == VestStatus.disconnected).length; break;
    }
    return Row(children: [
      CircleAvatar(backgroundColor: color.withOpacity(.15), child: Icon(icon, color: color)),
      const SizedBox(width: 8),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(.7))),
        Text('$value', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ]),
    ]);
  }
}

