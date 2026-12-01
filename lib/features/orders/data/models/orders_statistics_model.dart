import '../../domain/entities/orders_statistics_entity.dart';

final class const OrdersStatisticsModel({
  required super.deliveredCount,
  required super.inDeliveryCount,
  required super.totalCount
}) extends OrdersStatisticsEntity{

  factory OrdersStatisticsModel.fromJson(dynamic json)
  => OrdersStatisticsModel(
    deliveredCount: json["deliveredCount"] ?? 0,
    inDeliveryCount: json["inDeliveryCount"] ?? 0,
    totalCount: json["totalCount"] ?? 0
  );
}
