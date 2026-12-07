import '../../../reports/data/models/statement_json.dart';
import '../../domain/entities/notification_entity.dart';

final class const NotificationModel({
  required super.id,
  required super.eventType,
  required super.orderId,
  required super.title,
  required super.body,
  required super.createdAt,
  required super.isRead
}) extends NotificationEntity{

  factory NotificationModel.fromJson(dynamic json)
  => NotificationModel(
    id: (json["id"] as num).toInt(),
    eventType: jsonToNonEmptyString(json["eventType"]),
    orderId: (json["orderId"] as num?)?.toInt(),
    title: jsonToNonEmptyString(json["title"]) ?? '',
    body: jsonToNonEmptyString(json["body"]) ?? '',
    createdAt: jsonToLocalDate(json["createdAt"]),
    isRead: json["isRead"] == true
  );
}
