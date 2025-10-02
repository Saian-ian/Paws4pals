import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/vest_models.dart';
import '../providers/providers.dart';
import '../widgets/status_chip.dart';
import '../notifications/notification_service.dart';

class VestDetailsScreen extends ConsumerStatefulWidget {
  const VestDetailsScreen({super.key});

  @override
  ConsumerState<VestDetailsScreen> createState() => _VestDetailsScreenState();
}

class _VestDetailsScreenState extends ConsumerState<VestDetailsScreen> {
  StreamSubscription? _sub;
  VestReading? _latest;
  final List<VestStatusEvent> _timeline = [];

  @override
  void initState() {
    super.initState();
    _sub = ref.read(vestStreamProvider.stream).listen((reading) {
      setState(() {
        _latest = reading;
        _timeline.insert(
          0,
          VestStatusEvent(
            vestId: reading.vestId,
            status: reading.status,
            timestamp: reading.timestamp,
            description: 'BPM ${reading.heartBpm}, Temp ${reading.temperatureC.toStringAsFixed(1)}°C, Batt ${reading.batteryPercent.toStringAsFixed(0)}% ',
          ),
        );
        if (_timeline.length > 20) _timeline.removeLast();
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _triggerSOS() async {
    setState(() {
      _timeline.insert(0, VestStatusEvent(vestId: _latest?.vestId ?? '-', status: VestStatus.sos, timestamp: DateTime.now(), description: 'Manual SOS triggered'));
    });
    // Fire a local notification as an extra
    if (mounted) {
      await ref.read(notificationServiceProvider).showSos(_latest?.vestId ?? '-');
    }
  }

  Future<void> _callEmergency() async {
    final uri = Uri.parse('tel:911');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reading = _latest;

    return Scaffold(
      appBar: AppBar(title: const Text('Vest Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Vest #${reading?.vestId ?? '-'}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(children: [const Text('Current Status: '), StatusChip(status: reading?.status ?? VestStatus.disconnected)])
                    ]),
                  ),
                  FilledButton(
                    onPressed: _triggerSOS,
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
                    child: const Text('SOS'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Current Status', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                _infoRow(Icons.place, 'GPS coordinates', reading == null ? '-' : '${reading.latitude.toStringAsFixed(5)}, ${reading.longitude.toStringAsFixed(5)}'),
                _infoRow(Icons.favorite, 'BPM', reading == null ? '-' : '${reading.heartBpm} BPM'),
                _infoRow(Icons.hvac, 'Hoisting', 'No'),
                _infoRow(Icons.route, 'Distance', '1.2 km from base'),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _callEmergency,
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF5D5D)),
                    icon: const Icon(Icons.call),
                    label: const Text('Emergency Call'),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Timeline', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                for (final e in _timeline)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.bolt, color: e.status.color),
                    title: Text(e.description),
                    subtitle: Text(DateFormat('MMM d, y – h:mm a').format(e.timestamp)),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(icon, color: Colors.white70),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: const TextStyle(color: Colors.white70))),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
    );
  }
}
