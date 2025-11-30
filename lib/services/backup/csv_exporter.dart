import '../../features/transactions/data/models/transaction_model.dart';

class CsvExporter {
  static String exportToCsv(List<TransactionModel> list) {
    final buffer = StringBuffer();

    // header
    buffer.writeln("title,amount,category,date,isIncome");

    for (var t in list) {
      buffer.writeln(
          "${t.title},${t.amount},${t.category},${t.date.toIso8601String()},${t.isIncome}");
    }

    return buffer.toString();
  }
}
