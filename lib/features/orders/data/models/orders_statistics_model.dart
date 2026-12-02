import '../../domain/entities/orders_statistics_entity.dart';

final class const OrdersStatisticsModel({
  required super.deliveredCount,
  required super.inDeliveryCount,
  required super.activeCount,
  required super.totalCount
}) extends OrdersStatisticsEntity{

  factory OrdersStatisticsModel.fromJson(dynamic json)
  => OrdersStatisticsModel(
    deliveredCount: json["deliveredCount"] ?? json["delivered"] ?? 0,
    inDeliveryCount: json["inDeliveryCount"] ?? json["inDelivery"] ?? 0,
    activeCount: json["active"] ?? json["inDeliveryCount"] ?? 0,
    totalCount: json["totalCount"] ?? json["totalOrders"] ?? 0
  );
}
