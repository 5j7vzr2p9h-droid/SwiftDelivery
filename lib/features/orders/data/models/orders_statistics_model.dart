import '../../domain/entities/orders_statistics_entity.dart';

final class const OrdersStatisticsModel({
  required super.deliveredCount,
  required super.inDeliveryCount,
  required super.totalCount
}) extends OrdersStatisticsEntity{

  factory OrdersStatisticsModel.fromJson(dynamic json)
  => OrdersStatisticsModel(
    deliveredCount: json["deliveredCount"] ?? json["delivered"] ?? 0,
    inDeliveryCount: json["inDeliveryCount"] ?? json["active"] ?? 0,
    totalCount: json["totalCount"] ?? ((json["delivered"] ?? 0) + (json["active"] ?? 0) + (json["notDelivered"] ?? 0))
  );
}
