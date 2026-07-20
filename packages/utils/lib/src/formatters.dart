import 'package:intl/intl.dart';

class MobilityFormatters {
  MobilityFormatters._();

  static final NumberFormat _inrFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  static String formatInr(double amount) => _inrFormat.format(amount);

  static String formatDistanceKm(double km) => '${km.toStringAsFixed(1)} km';

  static String formatEtaMin(double minutes) => '${minutes.round()} min';
}
