import '../../domain/entities/statement_transaction_entity.dart';
import 'statement_json.dart';

final class const StatementTransactionModel({
  required super.amount,
  required super.date,
  required super.orderNumber,
  required super.note
}) extends StatementTransactionEntity{

  factory StatementTransactionModel.fromJson(dynamic json)
  => StatementTransactionModel(
    amount: jsonToNullableDouble(firstOf(json, const <String>["amount", "collectedAmount", "value"])) ?? 0.0,
    date: jsonToLocalDate(firstOf(json, const <String>[
      "collectedAtUtc", "settledAtUtc", "createdAtUtc", "dateUtc", "date"
    ])),
    orderNumber: jsonToNonEmptyString(firstOf(json, const <String>["orderNumber", "orderId"])),
    note: jsonToNonEmptyString(firstOf(json, const <String>["note", "notes", "description"]))
  );
}
