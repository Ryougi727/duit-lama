// lib/features/dashboard/presentation/widgets/monthly_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class MonthlyChart extends StatelessWidget {
  final Map<String, int> data; // ordered map "YYYY-MM" -> value

  const MonthlyChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    if (entries.isEmpty) {
      return SizedBox(
        height: 180,
        child: Center(child: Text('No data', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70))),
      );
    }

    // prepare bars
    final maxAbs = entries.map((e) => e.value.abs()).fold<int>(0, (p, n) => n > p ? n : p);
    final maxY = (maxAbs * 1.2).clamp(10, double.infinity).toDouble();

    final barGroups = List.generate(entries.length, (i) {
      final v = entries[i].value.toDouble();
      return BarChartGroupData(
        x: i,
        barsSpace: 4,
        barRods: [
          BarChartRodData(
            toY: v,
            width: 18,
            borderRadius: BorderRadius.circular(6),
            color: v >= 0 ? Colors.greenAccent : Colors.redAccent,
            rodStackItems: [],
          ),
        ],
      );
    });

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY,
          minY: -maxY,
          barGroups: barGroups,
          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= entries.length) return const SizedBox.shrink();
                  final label = entries[idx].key.split('-').map((s) => s).toList();
                  final month = label[1];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      month,
                      style: const TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        swapAnimationDuration: const Duration(milliseconds: 350),
        swapAnimationCurve: Curves.easeInOut,
      ),
    );
  }
}