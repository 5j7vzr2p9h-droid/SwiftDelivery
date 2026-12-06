/// A period of time in the device's local time, both ends included.
final class const DateRangeEntity({
  required final DateTime from,
  required final DateTime to
}){

  /// The whole days [from] the start of the first one [to] the end of the last one,
  /// cut at [now] so it never asks for the future.
  factory DateRangeEntity.wholeDays({
    required DateTime firstDay,
    required DateTime lastDay,
    required DateTime now
  }){
    final DateTime endOfLastDay = DateTime(lastDay.year, lastDay.month, lastDay.day + 1)
      .subtract(const Duration(milliseconds: 1));
    return DateRangeEntity(
      from: DateTime(firstDay.year, firstDay.month, firstDay.day),
      to: endOfLastDay.isAfter(now) ? now : endOfLastDay
    );
  }

  /// How many calendar days it touches, e.g. 1 for a single day.
  int get daysCount
  => DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays + 1;
}
