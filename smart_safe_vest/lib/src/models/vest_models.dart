import 'package:flutter/material.dart';

enum VestConnection { wifiMqtt, bluetooth, disconnected }

enum VestStatus { normal, lowBattery, sos, disconnected }

extension VestStatusX on VestStatus {
  Color get color {
    switch (this) {
      case VestStatus.normal:
        return const Color(0xFF00E676);
      case VestStatus.lowBattery:
        return const Color(0xFFFFC85C);
      case VestStatus.sos:
        return const Color(0xFFFF5D5D);
      case VestStatus.disconnected:
        return Colors.white70;
    }
  }

  String get label => switch (this) {
        VestStatus.normal => 'Normal',
        VestStatus.lowBattery => 'Low Battery',
        VestStatus.sos => 'SOS Alert',
        VestStatus.disconnected => 'Disconnected',
      };
}

class VestReading {
  final String vestId;
  final int heartBpm;
  final double temperatureC;
  final double batteryPercent;
  final double latitude;
  final double longitude;
  final VestStatus status;
  final DateTime timestamp;

  const VestReading({
    required this.vestId,
    required this.heartBpm,
    required this.temperatureC,
    required this.batteryPercent,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.timestamp,
  });

  factory VestReading.fromJson(Map<String, dynamic> json) {
    final gps = (json['gps'] as String? ?? '0,0').split(',');
    final lat = double.tryParse(gps.first.trim()) ?? 0;
    final lon = double.tryParse(gps.last.trim()) ?? 0;
    final statusString = (json['status'] as String? ?? 'Disconnected').toLowerCase();
    final status = switch (statusString) {
      'normal' => VestStatus.normal,
      'low' || 'low power' || 'low battery' => VestStatus.lowBattery,
      'sos' || 'alert' => VestStatus.sos,
      _ => VestStatus.disconnected,
    };
    return VestReading(
      vestId: json['id'].toString(),
      heartBpm: (json['bpm'] as num?)?.toInt() ?? 0,
      temperatureC: (json['temp'] as num?)?.toDouble() ?? 0,
      batteryPercent: (json['battery'] as num?)?.toDouble() ?? 0,
      latitude: lat,
      longitude: lon,
      status: status,
      timestamp: DateTime.tryParse(json['ts']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class VestStatusEvent {
  final String vestId;
  final VestStatus status;
  final DateTime timestamp;
  final String description;

  const VestStatusEvent({
    required this.vestId,
    required this.status,
    required this.timestamp,
    required this.description,
  });
}
