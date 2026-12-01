import '../../../../core/enums/order_status.dart';
import '../../domain/entities/order_entity.dart';

final class const OrderModel({
  required super.id,
  required super.number,
  required super.status,
  required super.customerName,
  required super.customerPhone,
  required super.address,
  required super.distanceInKm,
  required super.total
}) extends OrderEntity{

  factory OrderModel.fromJson(dynamic json)
  => OrderModel(
    id: json["id"],
    number: "${json["orderNumber"] ?? json["id"]}",
    status: OrderStatus.fromJson(json["status"]),
    customerName: json["customerName"] ?? '',
    customerPhone: json["customerPhone"] ?? '',
    address: json["address"] ?? '',
    distanceInKm: (json["distanceInKm"] as num?)?.toDouble(),
    total: ((json["total"] as num?) ?? 0).toDouble()
  );
}
