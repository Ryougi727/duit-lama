import 'package:hive/hive.dart';
import '../../../../services/local_storage/hive_boxes.dart';
import '../../../transactions/data/models/transaction_model.dart';

class SettingsRepository {
  Future<void> clearAllData() async {
    final box = Hive.box<TransactionModel>(HiveBoxes.transactions);
    await box.clear();
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final box = Hive.box<TransactionModel>(HiveBoxes.transactions);
    return box.values.toList();
  }

  Future<void> restore(List<TransactionModel> list) async {
    final box = Hive.box<TransactionModel>(HiveBoxes.transactions);
    await box.clear();
    for (var t in list) {
      await box.add(t);
    }
  }
}
