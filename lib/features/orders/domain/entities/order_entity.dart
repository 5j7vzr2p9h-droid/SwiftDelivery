import '../../../../core/enums/order_status.dart';

/// An order as listed, see [OrderDetailsEntity] for the rest of it.
class const OrderEntity({
  required final int id,
  /// What the rider and the customer know the order by, e.g. 3567.
  required final String number,
  /// Null when the backend sends a status the app doesn't know.
  required final OrderStatus? status,
  required final String customerName,
  required final String customerPhone,
  required final String address,
  /// From the rider to the customer, null when it's not known.
  required final double? distanceInKm,
  required final double total
});
