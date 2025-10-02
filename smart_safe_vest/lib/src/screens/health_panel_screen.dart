import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/vest_models.dart';
import '../providers/providers.dart';
import '../widgets/vital_chart.dart';
import '../widgets/vital_gauge.dart';
import '../widgets/status_chip.dart';

class HealthPanelScreen extends ConsumerStatefulWidget {
  const HealthPanelScreen({super.key});

  @override
  ConsumerState<HealthPanelScreen> createState() => _HealthPanelScreenState();
}

class _HealthPanelScreenState extends ConsumerState<HealthPanelScreen> {
  final List<double> _bpmSeries = [];
  final List<double> _tempSeries = [];
  StreamSubscription? _sub;
  VestStatus _status = VestStatus.disconnected;
  int _bpm = 0;
  double _temp = 0;
  double _battery = 0;

  @override
  void initState() {
    super.initState();
    _sub = ref.read(vestStreamProvider.stream).listen((reading) {
      setState(() {
        _bpm = reading.heartBpm;
        _temp = reading.temperatureC;
        _battery = reading.batteryPercent;
        _status = reading.status;
        _bpmSeries.add(_bpm.toDouble());
        _tempSeries.add(_temp);
        if (_bpmSeries.length > 50) _bpmSeries.removeAt(0);
        if (_tempSeries.length > 50) _tempSeries.removeAt(0);
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color batteryColor;
    String batteryText;
    if (_battery >= 60) {
      batteryColor = const Color(0xFF00E676);
      batteryText = 'FULL';
    } else if (_battery >= 30) {
      batteryColor = const Color(0xFFFFC85C);
      batteryText = 'LOW POWER';
    } else {
      batteryColor = const Color(0xFFFF5D5D);
      batteryText = 'CRITICAL';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Vitals & Health Monitoring Panel')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Vital Chart', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          VitalChart(series: _bpmSeries.isEmpty ? [0] : _bpmSeries, color: const Color(0xFF6EC6FF)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: VitalGauge(label: 'Heart Rate', value: '$_bpm BPM', icon: Icons.favorite, color: const Color(0xFFFF6B81))),
            Expanded(child: VitalGauge(label: 'Body Temp', value: '${_temp.toStringAsFixed(1)} °C', icon: Icons.thermostat, color: const Color(0xFFFFC85C))),
          ]),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text('Battery', style: TextStyle(color: Colors.white70)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(value: _battery / 100, color: batteryColor, minHeight: 10),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Chip(label: Text(batteryText), backgroundColor: batteryColor.withOpacity(0.2), side: BorderSide(color: batteryColor)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Health Status Indicator', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: const [
                    StatusChip(status: VestStatus.normal),
                    StatusChip(status: VestStatus.lowBattery),
                    StatusChip(status: VestStatus.sos),
                    StatusChip(status: VestStatus.disconnected),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [const Text('Current:'), const SizedBox(width: 8), StatusChip(status: VestStatus.normal)]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
