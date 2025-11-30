import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../common/ui/glass/glass_card.dart';

class WeeklyChart extends StatelessWidget {
  final List<double> income;
  final List<double> expense;

  const WeeklyChart({
    super.key,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderColor: Colors.white.withOpacity(0.2),
      borderRadius: 14,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Trend',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(show: false),
                lineTouchData: LineTouchData(enabled: true),

                // 2 Lines: income & expense
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      income.length,
                      (i) => FlSpot(i.toDouble(), income[i]),
                    ),
                    isCurved: true,
                    color: Colors.greenAccent,
                    barWidth: 3,
                    dotData: FlDotData(show: false),
                  ),
                  LineChartBarData(
                    spots: List.generate(
                      expense.length,
                      (i) => FlSpot(i.toDouble(), expense[i]),
                    ),
                    isCurved: true,
                    color: Colors.redAccent,
                    barWidth: 3,
                    dotData: FlDotData(show: false),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
