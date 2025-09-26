import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../widgets/status_chip.dart';
import '../widgets/vital_chart.dart';

class HealthPanelScreen extends ConsumerWidget {
  const HealthPanelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vest = ref.watch(selectedVestProvider);
    final historyAsync = ref.watch(vestHistoryProvider(vest?.id ?? ''));
    final values = historyAsync.asData?.value.map((v) => v.bpm).toList() ?? const <int>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        _Card(title: 'Vital Chart', child: SizedBox(height: 160, child: VitalChart(values: values))),
        const SizedBox(height: 12),
        _Card(
          title: 'Vitals',
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _Metric(label: 'Heart Rate', value: vest != null ? '${vest.bpm} BPM' : '--'),
            _Metric(label: 'Temp', value: vest != null ? '${vest.tempC.toStringAsFixed(1)} °C' : '--'),
            _Metric(label: 'Battery', value: vest != null ? '${vest.batteryPercent}%' : '--'),
          ]),
        ),
        const SizedBox(height: 12),
        _Card(
          title: 'Health Status',
          child: Wrap(spacing: 8, children: const [
            StatusChip(label: 'Normal', color: Color(0xFF4CAF50)),
            StatusChip(label: 'Irregular Vitals', color: Color(0xFFFFC107)),
            StatusChip(label: 'Unconscious', color: Color(0xFFE53935)),
          ]),
        ),
      ]),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});
  final String title; final Widget child;
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          child,
        ]),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label; final String value;
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(color: Colors.white.withOpacity(.7))),
      const SizedBox(height: 6),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
    ]);
  }
}

