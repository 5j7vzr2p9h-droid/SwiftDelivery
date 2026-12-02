/// The order's status as far as the rider is concerned, it moves in this order until it ends.
enum OrderStatus {
  /// Assigned to the rider, who hasn't picked it up yet.
  assigned,
  pickedUp,
  onTheWay,
  delivered,
  notDelivered,
  cancelled;

  /// Null when the backend sends a status the app doesn't know.
  static OrderStatus? fromJson(dynamic value)
  => OrderStatus.values.asNameMap()[value];

  /// Still with the rider, so it can move on, or be marked as not delivered.
  bool get isActive => this == assigned || this == pickedUp || this == onTheWay;
}
