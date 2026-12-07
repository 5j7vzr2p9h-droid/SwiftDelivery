import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/notification_entity.dart';

sealed class const NotificationsState();

final class const NotificationsInitialState() extends NotificationsState;

/// Loading the first page.
final class const NotificationsLoadingState() extends NotificationsState;

final class const NotificationsGetSuccessState({
  required final List<NotificationEntity> notifications,
  /// Every unread notification of the rider, the loaded ones or not.
  required final int unreadCount,
  required final bool hasReachedEnd,
  final bool isLoadingMore = false,
  final bool isMarkingAllAsRead = false,
  /// Set when loading the next page failed, the loaded pages stay in [notifications].
  final Failure? loadMoreFailure,
  /// Set once when refreshing the shown notifications failed, so they're what's still shown.
  final Failure? refreshFailure,
  /// Set once when marking them all as read failed.
  final Failure? markAllAsReadFailure
}) extends NotificationsState;

/// Failed to load the first page.
final class const NotificationsGetFailureState(final Failure failure) extends NotificationsState;
