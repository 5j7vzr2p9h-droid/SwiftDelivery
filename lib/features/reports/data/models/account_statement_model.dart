import '../../../../core/enums/order_status.dart';
import '../../domain/entities/account_statement_entity.dart';
import '../../domain/entities/statement_order_entity.dart';
import '../../domain/entities/statement_transaction_entity.dart';
import 'statement_json.dart';
import 'statement_order_model.dart';
import 'statement_transaction_model.dart';

/// The backend's `DriverAccount`.
final class const AccountStatementModel({
  required super.orders,
  required super.collections,
  required super.settlements,
  required super.collectedAmount,
  required super.settledAmount,
  required super.deliveryFees,
  required super.balance
}) extends AccountStatementEntity{

  factory AccountStatementModel.fromJson(dynamic json){
    // The totals may come at the top or in their own object.
    final dynamic totals = firstOf(json, const <String>["summary", "totals"]) ?? json;
    final List<StatementOrderModel> orders = jsonToList<StatementOrderModel>(
      firstOf(json, const <String>["orders", "orderRows"]),
      StatementOrderModel.fromJson
    );
    final List<StatementTransactionModel> collections = jsonToList<StatementTransactionModel>(
      firstOf(json, const <String>["collections", "collectionRows"]),
      StatementTransactionModel.fromJson
    );
    final List<StatementTransactionModel> settlements = jsonToList<StatementTransactionModel>(
      firstOf(json, const <String>["settlements", "settlementRows"]),
      StatementTransactionModel.fromJson
    );

    // Summed from the rows when the backend doesn't send the totals.
    final double collectedAmount = jsonToNullableDouble(
      firstOf(totals, const <String>["totalCollected", "collectedAmount", "collectionsTotal", "collected"])
    ) ?? _sum(collections);
    final double settledAmount = jsonToNullableDouble(
      firstOf(totals, const <String>["totalSettled", "settledAmount", "settlementsTotal", "settled"])
    ) ?? _sum(settlements);
    return AccountStatementModel(
      orders: orders,
      collections: collections,
      settlements: settlements,
      collectedAmount: collectedAmount,
      settledAmount: settledAmount,
      deliveryFees: jsonToNullableDouble(
        firstOf(totals, const <String>["totalDeliveryFees", "deliveryFees", "deliveryFeesTotal"])
      ) ?? orders
        .where((StatementOrderEntity order) => order.status == OrderStatus.delivered)
        .fold<double>(0.0, (double sum, StatementOrderEntity order) => sum + order.deliveryFee),
      balance: jsonToNullableDouble(
        firstOf(totals, const <String>["balance", "outstanding", "outstandingAmount", "cashOnHand", "amountDue"])
      ) ?? collectedAmount - settledAmount
    );
  }

  static double _sum(List<StatementTransactionEntity> transactions)
  => transactions.fold<double>(0.0, (double sum, StatementTransactionEntity transaction) => sum + transaction.amount);
}
