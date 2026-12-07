import '../../../../core/enums/order_status.dart';
import 'delivery_address_entity.dart';

/// An order as listed, see [OrderDetailsEntity] for the rest of it.
class const OrderEntity({
  required final int id,
  /// What the rider and the customer know the order by, e.g. 3567.
  required final String number,
  /// Null when the backend sends a status the app doesn't know.
  required final OrderStatus? status,
  required final String customerName,
  required final String customerPhone,
  required final DeliveryAddressEntity address,
  required final double total,
  /// What the rider collects from the customer, less than the [total] when it's already (partly) paid.
  required final double amountDue,
  required final double deliveryFee,
  /// Whether it can be marked as delivered now, only once the restaurant sent it out for delivery.
  required final bool canDeliver,
  /// Why it can't be delivered yet, when the backend tells.
  required final String? stateHint,
  /// The customer's note, e.g. which floor.
  required final String? note
}){

  /// What's been paid of the [total] so far, all of it once it's delivered.
  double get paidAmount => (total - amountDue).clamp(0.0, total);
}
