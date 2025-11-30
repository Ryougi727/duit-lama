// lib/services/backup/backup_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/transactions/data/models/transaction_model.dart';
import '../../common/utils/formatter.dart';

class BackupService {
  // ========== JSON EXPORT ==========
  static Future<File> exportJsonToFile(List<TransactionModel> data) async {
    final jsonString = jsonEncode(data.map((e) => e.toMap()).toList());
    final dir = await getDownloadsDirectory();
    final file = File("${dir!.path}/finance_backup.json");
    return file.writeAsString(jsonString);
  }

  static String exportJsonString(List<TransactionModel> data) {
    return jsonEncode(data.map((e) => e.toMap()).toList());
  }

  // ========== JSON IMPORT ==========
  static List<TransactionModel> importJsonString(String jsonString) {
    final list = jsonDecode(jsonString) as List;
    return list.map((e) => TransactionModel.fromMap(e)).toList();
  }

  // ========== CSV EXPORT ==========
  static Future<File> exportCsv(List<TransactionModel> data) async {
    final dir = await getDownloadsDirectory();
    final file = File("${dir!.path}/finance_export.csv");

    final header = "Title,Amount,Category,Date,isIncome\n";
    final rows = data.map((t) {
      return "${t.title},${t.amount},${t.category},${t.date.toIso8601String()},${t.isIncome}";
    }).join("\n");

    return file.writeAsString(header + rows);
  }

  // ========== PDF EXPORT ==========
  static Future<File> exportPdf(List<TransactionModel> data) async {
    final pdf = pw.Document();
    final dir = await getDownloadsDirectory();
    final file = File("${dir!.path}/finance_report.pdf");

    pdf.addPage(
      pw.Page(
        build: (ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Finance Report", style: pw.TextStyle(fontSize: 24)),
              pw.SizedBox(height: 16),
              ...data.map((t) => pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("${t.title} — ${Formatter.currency(t.amount)}"),
                      pw.Text("Category: ${t.category}"),
                      pw.Text("Date: ${t.date.toIso8601String()}"),
                      pw.SizedBox(height: 12),
                    ],
                  )),
            ],
          );
        },
      ),
    );

    final bytes = await pdf.save();
    return file.writeAsBytes(bytes);
  }
}
