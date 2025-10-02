import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/vest_models.dart';
import '../providers/providers.dart';
import '../widgets/summary_bar.dart';
import '../widgets/status_chip.dart';

class MonitoringScreen extends ConsumerStatefulWidget {
  const MonitoringScreen({super.key});

  @override
  ConsumerState<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends ConsumerState<MonitoringScreen> {
  final Map<String, Marker> _markers = {};
  GoogleMapController? _mapController;
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _sub = ref.read(vestStreamProvider.stream).listen(_onReading);
  }

  void _onReading(VestReading reading) {
    final markerId = MarkerId(reading.vestId);
    final marker = Marker(
      markerId: markerId,
      position: LatLng(reading.latitude, reading.longitude),
      infoWindow: InfoWindow(title: 'Vest ${reading.vestId}', snippet: '${reading.heartBpm} BPM · ${reading.temperatureC.toStringAsFixed(1)}°C'),
      icon: BitmapDescriptor.defaultMarkerWithHue(_markerHue(reading.status)),
    );
    setState(() => _markers[reading.vestId] = marker);
  }

  double _markerHue(VestStatus status) {
    switch (status) {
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

  @override
  void dispose() {
    _sub?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(vestSummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Safe Monitoring')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: const [
                StatusChip(status: VestStatus.normal, dense: true),
                SizedBox(width: 6),
                StatusChip(status: VestStatus.lowBattery, dense: true),
                SizedBox(width: 6),
                StatusChip(status: VestStatus.sos, dense: true),
                SizedBox(width: 6),
                StatusChip(status: VestStatus.disconnected, dense: true),
              ],
            ),
          ),
          Expanded(
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: GoogleMap(
                  initialCameraPosition: const CameraPosition(target: LatLng(7.092, 125.612), zoom: 10.5),
                  onMapCreated: (c) => _mapController = c,
                  markers: _markers.values.toSet(),
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SummaryBar(activeVests: summary.active, sosToday: summary.sosToday, offline: summary.offline),
          ),
        ],
      ),
    );
  }
}
