/// One of the rider's notifications, as kept by the backend.
class const NotificationEntity({
  required final int id,
  /// What it's about, e.g. `assigned` for an order given to the rider.
  required final String? eventType,
  /// The order it's about, null when it's about none.
  required final int? orderId,
  required final String title,
  required final String body,
  required final DateTime? createdAt,
  required final bool isRead
}){

  NotificationEntity markedAsRead()
  => NotificationEntity(
    id: id,
    eventType: eventType,
    orderId: orderId,
    title: title,
    body: body,
    createdAt: createdAt,
    isRead: true
  );
}
