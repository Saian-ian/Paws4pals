import 'package:flutter/material.dart';
import '../../core/models.dart';

Color statusColor(VestStatus s) {
  switch (s) {
    case VestStatus.normal:
      return const Color(0xFF4CAF50);
    case VestStatus.lowBattery:
      return const Color(0xFFFFC107);
    case VestStatus.sos:
      return const Color(0xFFE53935);
    case VestStatus.disconnected:
      return const Color(0xFFB0BEC5);
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color});
  final String label;
  final Color color;

  factory StatusChip.fromStatus(VestStatus s) => StatusChip(label: s.name.toUpperCase(), color: statusColor(s));

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }
}

