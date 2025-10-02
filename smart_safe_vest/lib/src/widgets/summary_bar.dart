import 'package:flutter/material.dart';

class SummaryBar extends StatelessWidget {
  final int activeVests;
  final int sosToday;
  final int offline;

  const SummaryBar({super.key, required this.activeVests, required this.sosToday, required this.offline});

  @override
  Widget build(BuildContext context) {
    Widget card(String title, String value, IconData icon, Color color) {
      return Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        card('Active Vests', activeVests.toString(), Icons.check_circle, const Color(0xFF00E676)),
        card('SOS Alerts Today', sosToday.toString(), Icons.warning_amber, const Color(0xFFFFC85C)),
        card('Offline', offline.toString(), Icons.power_settings_new, Colors.white),
      ],
    );
  }
}
