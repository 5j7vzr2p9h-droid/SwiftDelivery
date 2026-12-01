import '../../../../core/enums/order_status.dart';

class const OrderDetailsEntity({
  required final int id,
  required final String number,
  /// Null when the backend sends a status the app doesn't know.
  required final OrderStatus? status,
  required final String customerName,
  required final String customerPhone,
  required final DeliveryAddressEntity address,
  required final List<OrderItemEntity> items,
  /// The items' price, before the [deliveryFee].
  required final double subtotal,
  required final double deliveryFee,
  required final double total
}){

  OrderDetailsEntity copyWith({OrderStatus? status})
  => OrderDetailsEntity(
    id: id,
    number: number,
    status: status ?? this.status,
    customerName: customerName,
    customerPhone: customerPhone,
    address: address,
    items: items,
    subtotal: subtotal,
    deliveryFee: deliveryFee,
    total: total
  );
}

class const DeliveryAddressEntity({
  required final String description,
  /// Null when the customer didn't pin the location, so the [description] is searched for instead.
  required final double? latitude,
  required final double? longitude
});

class const OrderItemEntity({
  required final String name,
  required final int quantity
});
