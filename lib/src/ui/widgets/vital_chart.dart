import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class VitalChart extends StatelessWidget {
  const VitalChart({super.key, required this.values});
  final List<int> values;

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[];
    for (var i = 0; i < values.length; i++) {
      spots.add(FlSpot(i.toDouble(), values[i].toDouble()));
    }

    return LineChart(
      LineChartData(
        minY: 40,
        maxY: 160,
        gridData: FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFF59E4A8),
            barWidth: 3,
            dotData: const FlDotData(show: false),
          )
        ],
      ),
    );
  }
}

