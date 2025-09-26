enum VestStatus { normal, lowBattery, sos, disconnected }

VestStatus parseStatus(String? s) {
  switch ((s ?? '').toLowerCase()) {
    case 'normal':
      return VestStatus.normal;
    case 'low':
    case 'lowbattery':
    case 'low_battery':
      return VestStatus.lowBattery;
    case 'sos':
      return VestStatus.sos;
    default:
      return VestStatus.disconnected;
  }
}

class Vest {
  final String id;
  final int bpm;
  final double tempC;
  final double lat;
  final double lng;
  final int batteryPercent;
  final VestStatus status;
  final bool hoisting;
  final double distanceMeters;
  final DateTime timestamp;
  final bool sos;

  const Vest({
    required this.id,
    required this.bpm,
    required this.tempC,
    required this.lat,
    required this.lng,
    required this.batteryPercent,
    required this.status,
    required this.hoisting,
    required this.distanceMeters,
    required this.timestamp,
    required this.sos,
  });

  factory Vest.fromMap(Map<String, dynamic> j) {
    final gps = (j['gps'] ?? '').toString().split(',');
    final lat = gps.length == 2 ? double.tryParse(gps[0].trim()) ?? 0 : (j['lat'] ?? 0).toDouble();
    final lng = gps.length == 2 ? double.tryParse(gps[1].trim()) ?? 0 : (j['lng'] ?? 0).toDouble();
    return Vest(
      id: j['id']?.toString() ?? 'Vest',
      bpm: (j['bpm'] ?? 0).toInt(),
      tempC: (j['temp'] ?? j['temperature'] ?? 0).toDouble(),
      lat: lat,
      lng: lng,
      batteryPercent: _batteryToPercent(j['battery']),
      status: parseStatus(j['status']?.toString()),
      hoisting: (j['hoisting'] ?? false) == true,
      distanceMeters: (j['distance'] ?? 0).toDouble(),
      timestamp: DateTime.tryParse(j['timestamp']?.toString() ?? '') ?? DateTime.now(),
      sos: ((j['sos'] ?? false) == true) || (j['status']?.toString().toLowerCase() == 'sos'),
    );
  }
}

int _batteryToPercent(dynamic v) {
  if (v is int) return v.clamp(0, 100);
  final s = v?.toString().toLowerCase() ?? '';
  if (s == 'full' || s == 'high') return 90;
  if (s == 'medium') return 60;
  if (s == 'low') return 25;
  return 0;
}

