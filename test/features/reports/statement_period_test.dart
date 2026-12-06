import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/entities/date_range_entity.dart';
import 'package:white_label_delivery/core/enums/statement_period.dart';

void main(){
  final DateTime now = DateTime(2026, 12, 6, 15, 30);

  test("each period runs from the start of its first day until now", () {
    final DateRangeEntity today = StatementPeriod.today.rangeAt(now)!;
    expect(today.from, DateTime(2026, 12, 6));
    expect(today.to, now);
    expect(today.daysCount, 1);

    final DateRangeEntity week = StatementPeriod.last7Days.rangeAt(now)!;
    expect(week.from, DateTime(2026, 11, 30));
    expect(week.daysCount, 7);

    final DateRangeEntity month = StatementPeriod.thisMonth.rangeAt(now)!;
    expect(month.from, DateTime(2026, 12));
    expect(month.daysCount, 6);

    expect(StatementPeriod.custom.rangeAt(now), isNull);
  });

  test("picked days end at the end of the last one, or now when it's today", () {
    final DateRangeEntity past = DateRangeEntity.wholeDays(
      firstDay: DateTime(2026, 11, 1),
      lastDay: DateTime(2026, 11, 3),
      now: now
    );
    expect(past.from, DateTime(2026, 11));
    expect(past.to, DateTime(2026, 11, 4).subtract(const Duration(milliseconds: 1)));
    expect(past.daysCount, 3);

    final DateRangeEntity untilToday = DateRangeEntity.wholeDays(
      firstDay: DateTime(2026, 12, 1),
      lastDay: DateTime(2026, 12, 6),
      now: now
    );
    expect(untilToday.to, now);
  });

  test("counts the days across months", () {
    expect(DateRangeEntity(from: DateTime(2026, 9, 5), to: DateTime(2026, 12, 6)).daysCount, 93);
  });
}
