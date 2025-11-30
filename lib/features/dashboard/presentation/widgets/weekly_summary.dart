import 'package:flutter/material.dart';
import '../../../../common/ui/glass/glass_card.dart';
import '../../../../common/utils/formatter.dart';

class WeeklySummary extends StatelessWidget {
  final double income;
  final double expense;
  final double lastWeekBalance;

  const WeeklySummary({
    super.key,
    required this.income,
    required this.expense,
    required this.lastWeekBalance,
  });

  @override
  Widget build(BuildContext context) {
    final currentBalance = income - expense;
    final diff = currentBalance - lastWeekBalance;

    final trendUp = diff >= 0;

    return GlassCard(
      borderColor: Colors.white.withValues(alpha: 0.2),
      borderRadius: 14,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Weekly Summary",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                  )),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _summaryTile(
                  "Income",
                  Formatter.currency(income),
                  Colors.greenAccent,
                  Icons.arrow_downward_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryTile(
                  "Expense",
                  Formatter.currency(expense),
                  Colors.redAccent,
                  Icons.arrow_upward_rounded,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Balance comparison
          Row(
            children: [
              Icon(
                trendUp ? Icons.trending_up : Icons.trending_down,
                color: trendUp ? Colors.greenAccent : Colors.redAccent,
                size: 32,
              ),
              const SizedBox(width: 10),
              Text(
                trendUp
                    ? "+${Formatter.currency(diff)} vs last week"
                    : "${Formatter.currency(diff)} vs last week",
                style: TextStyle(
                  color: trendUp ? Colors.greenAccent : Colors.redAccent,
                  fontSize: 16,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _summaryTile(String title, String value, Color color, IconData icon) {
    return GlassCard(
      borderColor: Colors.white.withValues(alpha: 0.2),
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
