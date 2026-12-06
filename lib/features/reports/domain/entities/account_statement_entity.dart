import '../../../../core/enums/order_status.dart';
import 'statement_order_entity.dart';
import 'statement_transaction_entity.dart';

/// The rider's account for a period: their orders, the cash they collected, and what they settled.
class const AccountStatementEntity({
  required final List<StatementOrderEntity> orders,
  required final List<StatementTransactionEntity> collections,
  required final List<StatementTransactionEntity> settlements,
  /// Cash taken from the customers.
  required final double collectedAmount,
  /// Cash handed over to the restaurant.
  required final double settledAmount,
  required final double deliveryFees,
  /// Cash still with the rider, not settled yet.
  required final double balance
}){

  int get deliveredCount => _count(OrderStatus.delivered);

  int get notDeliveredCount => _count(OrderStatus.notDelivered);

  int _count(OrderStatus status)
  => orders.where((StatementOrderEntity order) => order.status == status).length;
}
