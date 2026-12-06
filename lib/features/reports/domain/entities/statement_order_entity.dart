import '../../../../core/enums/order_status.dart';

/// One of the rider's orders in their account statement.
class const StatementOrderEntity({
  /// Null when the backend doesn't send it, the order's details can't be opened then.
  required final int? id,
  required final String number,
  /// Null when the backend sends a status the app doesn't know.
  required final OrderStatus? status,
  required final double total,
  /// What the rider took from the customer for it.
  required final double collectedAmount,
  required final double deliveryFee,
  /// When it was delivered, or last changed, in local time.
  required final DateTime? date
});
