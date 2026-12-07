import '../../../../core/enums/order_status.dart';
import 'order_entity.dart';

class const OrderDetailsEntity({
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
  required final List<OrderItemEntity> items,
  /// The items' price, before the [discount], [tax], [serviceFee] and [deliveryFee].
  required final double subtotal,
  required final double discount,
  required final double tax,
  required final double serviceFee
}) extends OrderEntity{

  /// The same details, with what the backend answered after the order was moved along (e.g. its new status).
  OrderDetailsEntity withOrder(OrderEntity order)
  => OrderDetailsEntity(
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
    items: items,
    subtotal: subtotal,
    discount: discount,
    tax: tax,
    serviceFee: serviceFee
  );

  OrderDetailsEntity copyWith({OrderStatus? status, double? amountDue})
  => withOrder(OrderEntity(
    id: id,
    number: number,
    status: status ?? this.status,
    customerName: customerName,
    customerPhone: customerPhone,
    address: address,
    total: total,
    amountDue: amountDue ?? this.amountDue,
    deliveryFee: deliveryFee,
    // An order that ended can't be delivered anymore.
    canDeliver: canDeliver && (status?.isActive ?? true),
    stateHint: stateHint,
    note: note
  ));
}

class const OrderItemEntity({
  required final String name,
  required final int quantity,
  /// e.g. without onions.
  required final String? note
});
