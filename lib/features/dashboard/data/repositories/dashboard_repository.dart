// lib/features/dashboard/data/repositories/dashboard_repository.dart
import '../../../transactions/data/models/transaction_model.dart';

/// Lightweight repository for dashboard-specific aggregations.
/// Uses in-memory list passed from controller (TransactionController.items)
class DashboardRepository {
  final List<TransactionModel> items;

  DashboardRepository(this.items);

  double get totalIncome {
    double sum = 0;
    for (var t in items) {
      if (t.isIncome) sum += t.amount;
    }
    return sum;
  }

  double get totalExpense {
    double sum = 0;
    for (var t in items) {
      if (!t.isIncome) sum += t.amount;
    }
    return sum;
  }

  double get balance => totalIncome - totalExpense;

  /// monthly summary: returns Map&lt;"YYYY-MM", value&gt;
  Map<String, double> get monthlySummary {
    final Map<String, double> map = {};
    for (var t in items) {
      final key = "${t.date.year.toString().padLeft(4, '0')}-${t.date.month.toString().padLeft(2, '0')}";
      map[key] = (map[key] ?? 0) + (t.isIncome ? t.amount : -t.amount);
    }
    // Sort by key ascending
    final sorted = Map.fromEntries(map.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key)));
    return sorted;
  }

  /// category summary: Map&lt;category, totalValue&gt;
  Map<String, double> get categorySummary {
    final Map<String, double> map = {};
    for (var t in items) {
      map[t.category] = (map[t.category] ?? 0) + (t.isIncome ? t.amount : -t.amount);
    }
    return map;
  }
}
