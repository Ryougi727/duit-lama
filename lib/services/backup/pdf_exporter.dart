import 'package:pdf/widgets.dart' as pw;
import '../../features/transactions/data/models/transaction_model.dart';

class PdfExporter {
  static Future<pw.Document> exportToPdf(List<TransactionModel> list) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "Laporan Transaksi",
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 20),

            pw.Table.fromTextArray(
              headers: ["Judul", "Jumlah", "Kategori", "Tanggal", "Tipe"],
              data: list.map((t) {
                return [
                  t.title,
                  t.amount.toString(),
                  t.category,
                  t.date.toIso8601String(),
                  t.isIncome ? "Income" : "Expense"
                ];
              }).toList(),
            ),
          ],
        ),
      ),
    );

    return pdf;
  }
}
