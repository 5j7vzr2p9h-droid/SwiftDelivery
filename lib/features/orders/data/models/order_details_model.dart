import '../../../../core/enums/order_status.dart';
import '../../domain/entities/order_details_entity.dart';

final class const OrderDetailsModel({
  required super.id,
  required super.number,
  required super.status,
  required super.customerName,
  required super.customerPhone,
  required super.address,
  required super.items,
  required super.subtotal,
  required super.deliveryFee,
  required super.total
}) extends OrderDetailsEntity{

  factory OrderDetailsModel.fromJson(dynamic json)
  => OrderDetailsModel(
    id: json["id"],
    number: "${json["orderNumber"] ?? json["id"]}",
    status: OrderStatus.fromJson(json["status"]),
    customerName: json["customerName"] ?? '',
    customerPhone: json["customerPhone"] ?? '',
    address: DeliveryAddressModel.fromJson(<String, dynamic>{
      "description": json["address"] is String ? json["address"] : json["address"]?["description"],
      "latitude": json["latitude"] ?? json["address"]?["latitude"],
      "longitude": json["longitude"] ?? json["address"]?["longitude"]
    }),
    items: (((json["lines"] ?? json["items"]) as List?) ?? const <dynamic>[])
      .map<OrderItemEntity>(OrderItemModel.fromJson).toList(),
    subtotal: _toDouble(json["subtotal"] ?? json["Subtotal"]),
    deliveryFee: _toDouble(json["deliveryFee"]),
    total: _toDouble(json["total"])
  );
}

final class const DeliveryAddressModel({
  required super.description,
  required super.latitude,
  required super.longitude
}) extends DeliveryAddressEntity{

  factory DeliveryAddressModel.fromJson(dynamic json)
  => DeliveryAddressModel(
    description: json?["description"] ?? '',
    latitude: (json?["latitude"] as num?)?.toDouble(),
    longitude: (json?["longitude"] as num?)?.toDouble()
  );
}

final class const OrderItemModel({
  required super.name,
  required super.quantity
}) extends OrderItemEntity{

  factory OrderItemModel.fromJson(dynamic json)
  => OrderItemModel(
    name: json["name"] ?? '',
    quantity: json["quantity"] ?? 0
  );
}

double _toDouble(dynamic value) => ((value as num?) ?? 0).toDouble();
