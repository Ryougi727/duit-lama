// lib/features/dashboard/presentation/widgets/balance_card.dart
import 'package:flutter/material.dart';
import '../../../../common/ui/glass/glass_card.dart';
import '../../../../common/utils/formatter.dart';

class BalanceCard extends StatelessWidget {
  final double balance;
  final double income;
  final double expense;

  const BalanceCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    final balanceColor = balance >= 0 ? Colors.greenAccent : Colors.redAccent;
    return GlassCard(
      borderColor: Colors.white.withOpacity(0.2),
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          // Left: summary texts
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Balance', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                const SizedBox(height: 8),
                Text(Formatter.currency(balance),
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: balanceColor,
                    )),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Income', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                        Text(Formatter.currency(income), style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(width: 18),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Expense', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                        Text(Formatter.currency(expense), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Right: subtle decorative chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text('This month', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                const SizedBox(height: 6),
                Text(
                  Formatter.currency(income - expense),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
