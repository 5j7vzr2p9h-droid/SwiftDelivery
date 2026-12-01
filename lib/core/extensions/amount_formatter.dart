import 'package:intl/intl.dart';

extension AmountFormatter on num{
  /// Western digits whatever the locale, without the trailing zeros, e.g. 315 or 1,250.5.
  static final NumberFormat _format = NumberFormat("#,##0.##", "en");

  String get formatted => _format.format(this);
}
