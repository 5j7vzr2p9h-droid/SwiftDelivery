import '../../../../core/enums/order_status.dart';
import '../../domain/entities/statement_order_entity.dart';
import 'statement_json.dart';

final class const StatementOrderModel({
  required super.id,
  required super.number,
  required super.status,
  required super.total,
  required super.collectedAmount,
  required super.deliveryFee,
  required super.date
}) extends StatementOrderEntity{

  factory StatementOrderModel.fromJson(dynamic json){
    final dynamic id = firstOf(json, const <String>["orderId", "id"]);
    return StatementOrderModel(
      id: id is int ? id : int.tryParse("$id"),
      number: jsonToNonEmptyString(firstOf(json, const <String>["orderNumber", "number"])) ?? "${id ?? ''}",
      status: OrderStatus.fromJson(json["status"]),
      total: jsonToNullableDouble(firstOf(json, const <String>["orderTotal", "total"])) ?? 0.0,
      collectedAmount: jsonToNullableDouble(
        firstOf(json, const <String>["collectedAmount", "collected", "amountCollected"])
      ) ?? 0.0,
      deliveryFee: jsonToNullableDouble(json["deliveryFee"]) ?? 0.0,
      date: jsonToLocalDate(firstOf(json, const <String>[
        "deliveredAtUtc", "completedAtUtc", "updatedAtUtc", "assignedAtUtc", "createdAtUtc", "dateUtc", "date"
      ]))
    );
  }
}
