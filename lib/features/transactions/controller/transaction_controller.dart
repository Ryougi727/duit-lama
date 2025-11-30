// lib/features/transactions/controller/transaction_controller.dart
import 'package:flutter/foundation.dart';
import '../../transactions/data/models/transaction_model.dart';
import '../../transactions/data/repositories/transaction_repository.dart';

class TransactionController extends ChangeNotifier {
  final TransactionRepository repo = TransactionRepository();

  List<TransactionModel> _items = [];
  List<TransactionModel> get items => _items;

  // UI helpers
  bool isLoading = false;

  TransactionController() {
    load();
  }

  void _setLoading(bool v) {
    isLoading = v;
    notifyListeners();
  }

  void load() {
    _items = repo.getAll();
    notifyListeners();
  }

  Future<void> refresh() async {
    load();
  }

  Future<void> add(TransactionModel t) async {
    _setLoading(true);
    await repo.add(t);
    load();
    _setLoading(false);
  }

  Future<void> deleteAt(int index) async {
    _setLoading(true);
    await repo.deleteAt(index);
    load();
    _setLoading(false);
  }

  Future<void> updateAt(int index, TransactionModel t) async {
    _setLoading(true);
    await repo.updateAt(index, t);
    load();
    _setLoading(false);
  }

  // search and filter helpers
  List<TransactionModel> search(String q) {
    if (q.trim().isEmpty) return items;
    return repo.search(q);
  }

  List<TransactionModel> filterByDate(DateTime from, DateTime to) {
    return repo.filterByDate(from, to);
  }

  // aggregates
  int get totalIncome => items.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);
  int get totalExpense => items.where((t) => !t.isIncome).fold(0, (s, t) => s + t.amount);
  int get balance => totalIncome - totalExpense;

  // monthly grouped summary (Map: 'YYYY-MM' -> sum)
  Map<String, int> get monthlySummary {
    final Map<String, int> out = {};
    for (var t in items) {
      final key = "${t.date.year.toString().padLeft(4,'0')}-${t.date.month.toString().padLeft(2,'0')}";
      out[key] = (out[key] ?? 0) + (t.isIncome ? t.amount : -t.amount);
    }
    return out;
  }
}
