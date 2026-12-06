import '../../../../../core/entities/push_notification_entity.dart';

sealed class const PushNotificationsState();

final class const PushNotificationsInitialState() extends PushNotificationsState;

/// Arrived while the app is open. When the system didn't show it, only the app can.
final class const PushNotificationReceivedState(
  final PushNotificationEntity notification,
  {required final bool isShownBySystem}
) extends PushNotificationsState;

/// Tapped by the rider.
final class const PushNotificationOpenedState(final PushNotificationEntity notification) extends PushNotificationsState;
