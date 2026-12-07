import '../../../../core/models/paginated_list_model.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/entities/notifications_page_entity.dart';
import 'notification_model.dart';

final class const NotificationsPageModel({
  required super.pageIndex,
  required super.pageSize,
  required super.count,
  required super.items,
  required super.unread
}) extends NotificationsPageEntity{

  factory NotificationsPageModel.fromJson(dynamic json){
    final PaginatedListModel<NotificationEntity> page
      = PaginatedListModel<NotificationEntity>.fromJson(json, NotificationModel.fromJson);
    return NotificationsPageModel(
      pageIndex: page.pageIndex,
      pageSize: page.pageSize,
      count: page.count,
      items: page.items,
      unread: (json["unread"] as num?)?.toInt() ?? 0
    );
  }
}
