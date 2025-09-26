import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/providers.dart';
import '../../core/models.dart';
import '../../core/repository.dart';
import '../widgets/status_chip.dart';

class VestDetailsScreen extends ConsumerWidget {
  const VestDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vest = ref.watch(selectedVestProvider);
    final repo = ref.watch(repositoryProvider);
    if (vest == null) return const Center(child: Text('Waiting for vest data...'));
    final coords = '${vest.lat.toStringAsFixed(5)}, ${vest.lng.toStringAsFixed(5)}';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(vest.id, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)),
                  onPressed: () => repo.setSOS(vest.id, true),
                  icon: const Icon(Icons.sos), label: const Text('SOS'),
                ),
              ]),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _Info(icon: Icons.place_outlined, label: 'GPS', value: coords),
                _Info(icon: Icons.favorite, label: 'HR', value: '${vest.bpm} BPM'),
                _Info(icon: Icons.compress, label: 'Hoisting', value: vest.hoisting ? 'Active' : 'No'),
                _Info(icon: Icons.social_distance, label: 'Distance', value: '${vest.distanceMeters.toStringAsFixed(0)} m'),
              ]),
              const SizedBox(height: 12),
              StatusChip.fromStatus(vest.status),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE53935)),
                  onPressed: () async { final uri = Uri.parse('tel:911'); if (await canLaunchUrl(uri)) launchUrl(uri); },
                  icon: const Icon(Icons.call), label: const Text('Emergency Call'),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        _Timeline(vestId: vest.id),
      ]),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.label, required this.value});
  final IconData icon; final String label; final String value;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 18), const SizedBox(width: 8),
        Text('$label: ', style: TextStyle(color: Colors.white.withOpacity(.7))),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _Timeline extends ConsumerWidget {
  const _Timeline({required this.vestId});
  final String vestId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(vestHistoryProvider(vestId));
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Recent Updates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          history.when(
            data: (items) => Column(children: items.reversed.take(10).map((v) => ListTile(
              dense: true,
              leading: const Icon(Icons.timeline),
              title: Text('BPM ${v.bpm} | Temp ${v.tempC}°C | Battery ${v.batteryPercent}%'),
              subtitle: Text(v.timestamp.toLocal().toString()),
            )).toList()),
            loading: () => const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
          ),
        ]),
      ),
    );
  }
}

