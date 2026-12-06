import '../entities/date_range_entity.dart';

/// The periods the rider's account statement is shown for.
enum StatementPeriod {
  today,
  last7Days,
  thisMonth,
  /// Days the rider picks, up to [maxDays].
  custom;

  /// The longest period the backend answers for, it refuses a longer one with "Invalid range.".
  static const int maxDays = 93;

  /// The period's days up to [now], null for [custom], whose days are picked.
  DateRangeEntity? rangeAt(DateTime now) => switch(this){
    today => DateRangeEntity.wholeDays(firstDay: now, lastDay: now, now: now),
    last7Days => DateRangeEntity.wholeDays(
      firstDay: DateTime(now.year, now.month, now.day - 6),
      lastDay: now,
      now: now
    ),
    thisMonth => DateRangeEntity.wholeDays(firstDay: DateTime(now.year, now.month), lastDay: now, now: now),
    custom => null
  };
}
