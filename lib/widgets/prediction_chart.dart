import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/weather_data.dart';

class PredictionChart extends StatelessWidget {
  final List<DailyData> series;

  const PredictionChart({super.key, required this.series});

  @override
  Widget build(BuildContext context) {
    final maxY = series.fold<double>(0.0, (p, e) => e.et0 > p ? e.et0 : p) + 1.0;
    return SizedBox(
      height: 320,
      child: BarChart(
        BarChartData(
          maxY: maxY.clamp(1.0, 100.0),
          gridData: FlGridData(show: true),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= series.length) return const SizedBox.shrink();
                  final date = series[idx].date;
                  return Text('${date.day}/${date.month}', style: const TextStyle(fontSize: 9));
                },
              ),
            ),
          ),
          barGroups: series.asMap().entries.map((e) {
            final idx = e.key;
            final day = e.value;
            return BarChartGroupData(
              x: idx,
              barRods: [
                BarChartRodData(toY: day.et0, width: 14, color: day.isPrediction ? Colors.lightBlueAccent : Colors.blueAccent),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}