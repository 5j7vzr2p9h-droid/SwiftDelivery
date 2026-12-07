/// What the backend did when notifications were marked as read.
class const NotificationsReadResultEntity({
  /// How many were unread and are read now.
  required final int marked,
  /// The rider's notifications still unread, the bell's count.
  required final int unread
});
