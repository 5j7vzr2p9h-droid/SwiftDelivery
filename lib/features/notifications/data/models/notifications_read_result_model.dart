import '../../domain/entities/notifications_read_result_entity.dart';

final class const NotificationsReadResultModel({
  required super.marked,
  required super.unread
}) extends NotificationsReadResultEntity{

  factory NotificationsReadResultModel.fromJson(dynamic json)
  => NotificationsReadResultModel(
    marked: (json["marked"] as num?)?.toInt() ?? 0,
    unread: (json["unread"] as num?)?.toInt() ?? 0
  );
}
