import '../../../../core/entities/paginated_list_entity.dart';
import 'notification_entity.dart';

/// A page of the rider's notifications, newest first.
class const NotificationsPageEntity({
  required super.pageIndex,
  required super.pageSize,
  required super.count,
  required super.items,
  /// Every unread notification of the rider, not only this page's: the bell's count.
  required final int unread
}) extends PaginatedListEntity<NotificationEntity>;
