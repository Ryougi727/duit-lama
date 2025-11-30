// lib/features/transactions/data/models/transaction_model.dart
import 'package:hive/hive.dart';

// We will use a manual adapter below to avoid dependency on build_runner.
// TypeId must be unique in your app. We're using 0 (consistent with earlier examples).
class TransactionModel {
  String title;
  int amount;
  String category;
  DateTime date;
  bool isIncome;

  TransactionModel({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
  });

  // helper to convert to Map (useful for export)
  Map<String, dynamic> toMap() => {
        'title': title,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String(),
        'isIncome': isIncome,
      };

  static TransactionModel fromMap(Map<String, dynamic> m) => TransactionModel(
        title: m['title'] as String,
        amount: (m['amount'] is int) ? m['amount'] as int : int.parse(m['amount'].toString()),
        category: m['category'] as String,
        date: DateTime.parse(m['date'] as String),
        isIncome: m['isIncome'] as bool,
      );
}

// MANUAL Hive TypeAdapter so build_runner is NOT required.
class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 0;

  @override
  TransactionModel read(BinaryReader reader) {
    // read in same order as written
    final title = reader.readString();
    final amount = reader.readInt();
    final category = reader.readString();
    final dateMillis = reader.readInt();
    final isIncome = reader.readBool();
    return TransactionModel(
      title: title,
      amount: amount,
      category: category,
      date: DateTime.fromMillisecondsSinceEpoch(dateMillis),
      isIncome: isIncome,
    );
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer.writeString(obj.title);
    writer.writeInt(obj.amount);
    writer.writeString(obj.category);
    writer.writeInt(obj.date.millisecondsSinceEpoch);
    writer.writeBool(obj.isIncome);
  }
}
