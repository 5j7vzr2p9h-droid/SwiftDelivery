import 'package:dio/dio.dart';

import '../../../../core/entities/date_range_entity.dart';
import '../../../../core/utils/api_endpoints.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../models/account_statement_model.dart';

abstract interface class ReportsRemoteDatasource{
  Future<AccountStatementModel> getAccountStatement(DateRangeEntity range);
}

final class const ReportsRemoteDatasourceImpl(final Dio _dio) implements ReportsRemoteDatasource{

  @override
  Future<AccountStatementModel> getAccountStatement(DateRangeEntity range)
  => ApiErrorHandler.guard<AccountStatementModel>(() async{
    final Response response = await _dio.get(
      ApiEndpoints.account,
      queryParameters: <String, dynamic>{
        "fromUtc": range.from.toUtc().toIso8601String(),
        "toUtc": range.to.toUtc().toIso8601String()
      }
    );
    // Read whether or not the backend wraps it in "data".
    return AccountStatementModel.fromJson(response.data["data"] ?? response.data);
  });
}
