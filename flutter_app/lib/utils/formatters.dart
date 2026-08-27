import 'package:intl/intl.dart';

class Fmt {
  static String currency(double amount) {
    final f = NumberFormat.currency(locale: 'en_IN', symbol: 'Rs. ', decimalDigits: 0);
    return f.format(amount);
  }

  static String currencyFull(double amount) {
    final f = NumberFormat.currency(locale: 'en_IN', symbol: 'Rs. ', decimalDigits: 2);
    return f.format(amount);
  }

  static String date(String iso) {
    if (iso.isEmpty) return '-';
    try { return DateFormat('dd MMM yyyy').format(DateTime.parse(iso)); }
    catch (_) { return iso; }
  }

  static String dateTime(String iso) {
    if (iso.isEmpty) return '-';
    try { return DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(iso)); }
    catch (_) { return iso; }
  }

  static String shortDate(String iso) {
    if (iso.isEmpty) return '-';
    try { return DateFormat('dd/MM/yy').format(DateTime.parse(iso)); }
    catch (_) { return iso; }
  }
}
