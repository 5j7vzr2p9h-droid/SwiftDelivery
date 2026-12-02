import '../../domain/entities/delivery_result_entity.dart';
import 'order_model.dart';

final class const DeliveryResultModel({
  required super.collectedAmount
}) extends DeliveryResultEntity{

  factory DeliveryResultModel.fromJson(dynamic json)
  => DeliveryResultModel(collectedAmount: jsonToDouble(json["collectedAmount"]));
}
