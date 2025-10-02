import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class VitalChart extends StatefulWidget {
  final List<double> series;
  final Color color;
  const VitalChart({super.key, required this.series, required this.color});

  @override
  State<VitalChart> createState() => _VitalChartState();
}

class _VitalChartState extends State<VitalChart> {
  @override
  Widget build(BuildContext context) {
    final List<FlSpot> spots = [
      for (int i = 0; i < widget.series.length; i++) FlSpot(i.toDouble(), widget.series[i])
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          height: 160,
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  barWidth: 3,
                  color: widget.color,
                  belowBarData: BarAreaData(show: true, color: widget.color.withOpacity(0.15)),
                  dotData: const FlDotData(show: false),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
