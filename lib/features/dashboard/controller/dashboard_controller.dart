import 'package:flutter/material.dart';
import '../../transactions/controller/transaction_controller.dart';

class DashboardController extends ChangeNotifier{
  final TransactionController trx;

  DashboardController(this.trx);

  double get balance => (trx.balance).toDouble();
  double get totalIncome => (trx.totalIncome).toDouble();
  double get totalExpense => (trx.totalExpense).toDouble();

  // Monthly summary
  Map<String, int> get monthlySummary => trx.monthlySummary;

  // Category breakdown by summing transactions per category
  Map<String, int> get categorySummary {
    final Map<String, int> out = {};
    for (var t in trx.items) {
      out[t.category] = (out[t.category] ?? 0) + (t.isIncome ? t.amount : -t.amount);
    }
    return out;
  }

  List<MapEntry<String, int>> topCategories(int count) {
    final data = categorySummary.entries.toList()
      ..sort((a, b) => b.value.abs().compareTo(a.value.abs()));
    return data.take(count).toList();
  }
}
