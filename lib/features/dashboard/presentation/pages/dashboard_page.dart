// lib/features/dashboard/presentation/pages/dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/ui/glass/glass_background.dart';
import '../../../../common/ui/glass/glass_appbar.dart';
import '../../../../common/ui/glass/glass_card.dart';
import '../../../../common/constants/app_padding.dart';
import '../../../transactions/controller/transaction_controller.dart';
import '../../../categories/controller/category_controller.dart';
import '../../controller/dashboard_controller.dart';
import '../widgets/balance_card.dart';
import '../widgets/summary_tiles.dart';
import '../widgets/monthly_chart.dart';
import '../widgets/donut_chart.dart';
import '../../../../common/utils/formatter.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  Widget build(BuildContext context) {
    final trx = Provider.of<TransactionController>(context);
    final catCtrl = Provider.of<CategoryController>(context);
    final dash = DashboardController(trx);

    // Prepare categorySummary and map categories
    final Map<String, int> catSummary = dash.categorySummary; // may be signed (+/-)
    final Map<String, dynamic> catMap = {}; // name -> CategoryModel
    for (var c in catCtrl.items) {
      catMap[c.name] = c;
    }

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: "Dashboard"),
        body: Padding(
          padding: AppPadding.screen,
          child: ListView(
            children: [
              // Balance
              BalanceCard(
                balance: dash.balance,
                income: dash.totalIncome,
                expense: dash.totalExpense,
              ),
              const SizedBox(height: 16),

              // Summary row
              Row(
                children: [
                  SummaryTile(
                    icon: Icons.arrow_downward,
                    label: 'Income',
                    value: Formatter.currency(dash.totalIncome),
                    color: Colors.greenAccent,
                  ),
                  const SizedBox(width: 12),
                  SummaryTile(
                    icon: Icons.arrow_upward,
                    label: 'Expense',
                    value: Formatter.currency(dash.totalExpense),
                    color: Colors.redAccent,
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Row: Donut + Monthly Chart
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: DonutChart(
                      data: Map.from(catSummary),
                      categoriesMap: Map.fromEntries(catCtrl.items.map((c) => MapEntry(c.name, c))),
                      height: 220,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 5,
                    child: GlassCard(
                      borderRadius: 14,
                      borderColor: Colors.white.withValues(alpha: 0.2), // Updated from withOpacity
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Monthly', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
                          const SizedBox(height: 12),
                          MonthlyChart(data: dash.monthlySummary),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Top categories (list)
              GlassCard(
                borderColor: Colors.white.withValues(alpha: 0.2), // Updated from withOpacity
                borderRadius: 14,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Top Categories', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
                    const SizedBox(height: 12),
                    ...dash.topCategories(6).map((e) {
                      final label = e.key;
                      final amt = e.value;
                      final cat = catCtrl.items.firstWhere((c) => c.name == label, orElse: () => catCtrl.items.first);
                      final color = Color(cat.colorValue);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: Color(cat.colorValue).withValues(alpha: 0.12),
                          child: Icon(IconData(cat.iconCodePoint, fontFamily: 'MaterialIcons'), color: color),
                        ),
                        title: Text(label, style: const TextStyle(color: Colors.white)),
                        trailing: Text(Formatter.currency(amt.abs()), style: const TextStyle(color: Colors.white)),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}