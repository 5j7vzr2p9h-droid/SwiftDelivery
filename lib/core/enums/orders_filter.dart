enum OrdersFilter {
  /// The orders still on their way.
  active,
  /// The delivered, not delivered and cancelled orders.
  finished;

  String get toJson => name;
}
