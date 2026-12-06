import 'package:intl/intl.dart';

extension DateFormatter on DateTime{
  /// e.g. 6 ديسمبر 2026.
  String formattedDate(String locale) => DateFormat.yMMMd(locale).format(this);

  /// e.g. 6 ديسمبر، 3:45 م.
  String formattedDayAndTime(String locale) => DateFormat.MMMd(locale).add_jm().format(this);
}
