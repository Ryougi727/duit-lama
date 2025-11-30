import 'dart:convert';
import '../../features/transactions/data/models/transaction_model.dart';

class JsonExporter {
  static String exportToJson(List<TransactionModel> list) {
    final data = list.map((t) {
      return {
        "title": t.title,
        "amount": t.amount,
        "category": t.category,
        "date": t.date.toIso8601String(),
        "isIncome": t.isIncome,
      };
    }).toList();

    return jsonEncode(data);
  }

  static List<TransactionModel> importFromJson(String jsonStr) {
    final decoded = jsonDecode(jsonStr);

    return decoded.map<TransactionModel>((item) {
      return TransactionModel(
        title: item["title"],
        amount: item["amount"],
        category: item["category"],
        date: DateTime.parse(item["date"]),
        isIncome: item["isIncome"],
      );
    }).toList();
  }
}
