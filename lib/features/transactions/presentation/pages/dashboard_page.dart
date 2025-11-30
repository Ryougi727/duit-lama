// lib/features/dashboard/presentation/pages/dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/ui/glass/glass_background.dart';
import '../../../../common/ui/glass/glass_appbar.dart';
import '../../../../common/ui/glass/glass_card.dart';
import '../../../../common/widgets/empty_state.dart';
import '../../../../common/widgets/error_state.dart';
import '../../../transactions/controller/transaction_controller.dart';
import '../../../categories/controller/category_controller.dart';
import '../../../dashboard/controller/dashboard_controller.dart';
import '../../../dashboard/presentation/widgets/donut_chart.dart';
import '../../../dashboard/presentation/widgets/monthly_chart.dart';
import '../../../../common/utils/formatter.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final trx = context.read<TransactionController>();
      final cat = context.read<CategoryController>();
      trx.load();
      cat.load();
    } catch (e) {
      _error = "Gagal memuat data dashboard. ${e.toString()}";
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trx = context.watch<TransactionController>();
    final catCtrl = context.watch<CategoryController>();
    final dash = DashboardController(trx);

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: "Dashboard"),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : (_error != null)
                  ? ErrorState(message: _error!, onRetry: _initData)
                  : _buildBody(dash, catCtrl),
        ),
      ),
    );
  }

  Widget _buildBody(DashboardController dash, CategoryController catCtrl) {
    // categorySummary returns Map<String,int>
    final catSummary = dash.categorySummary;
    final hasTransactions = dash.totalIncome != 0 || dash.totalExpense != 0;

    if (!hasTransactions) {
      return EmptyState(
        icon: Icons.auto_graph_rounded,
        title: "Belum ada data keuangan",
        description: "Mulai catat transaksi agar ringkasan dan grafik muncul di sini.",
        buttonText: "Tambah Transaksi",
        onButtonPressed: () {
          // try to navigate to add transaction (Nav or route)
          // Nav.push(context, const TransactionFormPage());
        },
      );
    }

    return ListView(
      children: [
        GlassCard(
          borderColor: Colors.white.withOpacity(0.2),
          borderRadius: 14,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Saldo", style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(Formatter.currency(dash.balance), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text("Income: ${Formatter.currency(dash.totalIncome)}", style: const TextStyle(color: Colors.greenAccent)),
                            const SizedBox(width: 12),
                            Text("Expense: ${Formatter.currency(dash.totalExpense)}", style: const TextStyle(color: Colors.redAccent)),
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              )
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Donut + Monthly
        Row(
          children: [
            Expanded(
              flex: 5,
              child: DonutChart(
                data: catSummary,
                categoriesMap: Map.fromEntries(catCtrl.items.map((c) => MapEntry(c.name, c))),
                height: 200,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 5,
              child: GlassCard(
                borderColor: Colors.white.withValues(alpha: 0.2), // Updated from withOpacity
                borderRadius: 14,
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

        const SizedBox(height: 12),

        // Top categories quick list
        GlassCard(
          borderColor: Colors.white.withOpacity(0.2),
          borderRadius: 14,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Top Categories", style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
              const SizedBox(height: 8),
              ...dash.topCategories(6).map((e) {
                final cat = catCtrl.items.firstWhere((c) => c.name == e.key, orElse: () => catCtrl.items.first);
                final color = Color(cat.colorValue);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.12), child: Icon(IconData(cat.iconCodePoint, fontFamily: 'MaterialIcons'), color: color)),
                  title: Text(e.key, style: const TextStyle(color: Colors.white)),
                  trailing: Text(Formatter.currency(e.value.abs()), style: const TextStyle(color: Colors.white)),
                );
              }),
            ],
          ),
        )
      ],
    );
  }
}