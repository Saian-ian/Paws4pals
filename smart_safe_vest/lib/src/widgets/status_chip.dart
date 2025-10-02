import 'package:flutter/material.dart';
import '../models/vest_models.dart';

class StatusChip extends StatelessWidget {
  final VestStatus status;
  final bool dense;
  const StatusChip({super.key, required this.status, this.dense = false});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(status.label),
      backgroundColor: status == VestStatus.disconnected ? Colors.white24 : status.color.withOpacity(0.2),
      side: BorderSide(color: status.color, width: 1.25),
      labelStyle: TextStyle(
        color: status == VestStatus.disconnected ? Colors.white70 : status.color,
        fontWeight: FontWeight.w600,
      ),
      padding: dense ? const EdgeInsets.symmetric(horizontal: 6, vertical: 0) : const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
