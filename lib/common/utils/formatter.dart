import 'package:intl/intl.dart';

class Formatter {
  static String currency(num value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ').format(value);
  }

  static String date(DateTime date) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  static String dateShort(DateTime date) {
    return DateFormat('dd/MM/yy', 'id_ID').format(date);
  }
}