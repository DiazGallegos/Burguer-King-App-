import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final _currencyFormat = NumberFormat.currency(
    locale: 'es_MX',
    symbol: '\$',
    decimalDigits: 2,
  );

  static final _dateFormat = DateFormat('dd/MM/yyyy', 'es');
  static final _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm', 'es');
  static final _timeFormat = DateFormat('HH:mm', 'es');

  /// Format a number as Mexican Pesos: $99.00
  static String currency(double amount) => _currencyFormat.format(amount);

  /// Format a date as dd/MM/yyyy
  static String date(DateTime dt) => _dateFormat.format(dt);

  /// Format a date as dd/MM/yyyy HH:mm
  static String dateTime(DateTime dt) => _dateTimeFormat.format(dt);

  /// Format time as HH:mm
  static String time(DateTime dt) => _timeFormat.format(dt);

  /// Relative time: "Hace 5 min", "Hace 2 h", "Ayer"
  static String relativeTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) return 'Justo ahora';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    if (diff.inDays == 1) return 'Ayer';
    if (diff.inDays < 7) return 'Hace ${diff.inDays} días';
    return date(dt);
  }
}
