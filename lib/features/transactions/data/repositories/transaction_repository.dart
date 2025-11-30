// lib/features/transactions/data/repositories/transaction_repository.dart
import 'package:hive/hive.dart';
import '../../../../services/local_storage/hive_boxes.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  final Box<TransactionModel> _box = Hive.box<TransactionModel>(HiveBoxes.transactions);

  Future<int> add(TransactionModel item) async {
    // returns auto key (index key)
    return await _box.add(item);
  }

  List<TransactionModel> getAll() {
    return _box.values.toList();
  }

  Future<void> deleteAt(int index) async {
    await _box.deleteAt(index);
  }

  Future<void> updateAt(int index, TransactionModel item) async {
    await _box.putAt(index, item);
  }

  // utility: get by index
  TransactionModel? getAt(int index) {
    if (index < 0 || index >= _box.length) return null;
    return _box.getAt(index);
  }

  // search by text
  List<TransactionModel> search(String q) {
    final lower = q.toLowerCase();
    return _box.values.where((t) =>
      t.title.toLowerCase().contains(lower) ||
      t.category.toLowerCase().contains(lower)
    ).toList();
  }

  // filter by date range
  List<TransactionModel> filterByDate(DateTime from, DateTime to) {
    return _box.values.where((t) => t.date.isAfter(from.subtract(const Duration(seconds:1))) && t.date.isBefore(to.add(const Duration(days:1)))).toList();
  }

  Future<void> clearAll() async {
    await _box.clear();
  }

  int get length => _box.length;
}