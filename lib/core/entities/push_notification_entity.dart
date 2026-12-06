/// A notification the backend pushed to the rider.
class const PushNotificationEntity({
  required final String? title,
  required final String? body,
  /// The order it's about, null when it's about none.
  required final int? orderId
});
