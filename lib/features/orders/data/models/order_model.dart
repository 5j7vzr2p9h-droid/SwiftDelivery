import '../../../../core/enums/order_status.dart';
import '../../domain/entities/order_entity.dart';
import 'delivery_address_model.dart';

/// The backend's `DriverOrder`.
final class const OrderModel({
  required super.id,
  required super.number,
  required super.status,
  required super.customerName,
  required super.customerPhone,
  required super.address,
  required super.total,
  required super.amountDue,
  required super.deliveryFee,
  required super.canDeliver,
  required super.stateHint,
  required super.note
}) extends OrderEntity{

  factory OrderModel.fromJson(dynamic json)
  => OrderModel(
    id: json["id"],
    number: "${json["orderNumber"] ?? json["id"]}",
    status: OrderStatus.fromJson(json["status"]),
    customerName: json["customerName"] ?? '',
    customerPhone: json["customerPhone"] ?? '',
    address: DeliveryAddressModel.fromJson(json),
    total: jsonToDouble(json["total"]),
    amountDue: jsonToDouble(json["amountDue"] ?? json["total"]),
    deliveryFee: jsonToDouble(json["deliveryFee"]),
    canDeliver: json["canDeliver"] ?? false,
    stateHint: _nonEmpty(json["stateHint"]),
    note: _nonEmpty(json["note"])
  );
}

/// The backend's decimals, 0 when missing.
double jsonToDouble(dynamic value) => ((value as num?) ?? 0).toDouble();

String? _nonEmpty(dynamic value) => value is String && value.trim().isNotEmpty ? value.trim() : null;
