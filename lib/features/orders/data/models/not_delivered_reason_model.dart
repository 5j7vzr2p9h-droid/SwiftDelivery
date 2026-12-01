import '../../domain/entities/not_delivered_reason_entity.dart';

final class const NotDeliveredReasonModel({
  required super.id,
  required super.name
}) extends NotDeliveredReasonEntity{

  factory NotDeliveredReasonModel.fromJson(dynamic json)
  => NotDeliveredReasonModel(
    id: json["id"],
    name: json["name"] ?? ''
  );
}
