import '../../domain/entities/order_details_entity.dart';
import 'order_model.dart';

/// The backend's `DriverOrder` with its lines and prices.
final class const OrderDetailsModel({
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
  required super.note,
  required super.items,
  required super.subtotal,
  required super.discount,
  required super.tax,
  required super.serviceFee
}) extends OrderDetailsEntity{

  factory OrderDetailsModel.fromJson(dynamic json){
    final OrderModel order = OrderModel.fromJson(json);
    return OrderDetailsModel(
      id: order.id,
      number: order.number,
      status: order.status,
      customerName: order.customerName,
      customerPhone: order.customerPhone,
      address: order.address,
      total: order.total,
      amountDue: order.amountDue,
      deliveryFee: order.deliveryFee,
      canDeliver: order.canDeliver,
      stateHint: order.stateHint,
      note: order.note,
      items: ((json["lines"] as List?) ?? const <dynamic>[])
        .map<OrderItemEntity>(OrderItemModel.fromJson).toList(),
      subtotal: jsonToDouble(json["subtotal"]),
      discount: jsonToDouble(json["discount"]),
      tax: jsonToDouble(json["tax"]),
      serviceFee: jsonToDouble(json["service"])
    );
  }
}

final class const OrderItemModel({
  required super.name,
  required super.quantity,
  required super.note
}) extends OrderItemEntity{

  factory OrderItemModel.fromJson(dynamic json){
    final String note = (json["note"] ?? '').trim();
    return OrderItemModel(
      name: json["name"] ?? '',
      quantity: (json["quantity"] as num?)?.toInt() ?? 0,
      note: note.isEmpty ? null : note
    );
  }
}
