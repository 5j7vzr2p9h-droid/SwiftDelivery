import 'package:dio/dio.dart';

import '../../../../core/utils/api_endpoints.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../models/rider_model.dart';

abstract interface class ProfileRemoteDatasource{
  Future<RiderModel> getProfile();
}

final class const ProfileRemoteDatasourceImpl(final Dio _dio) implements ProfileRemoteDatasource{

  @override
  Future<RiderModel> getProfile() => ApiErrorHandler.guard<RiderModel>(() async{
    final Response response = await _dio.get(ApiEndpoints.profile);
    // Read whether or not the backend wraps it in "data".
    return RiderModel.fromJson(response.data["data"] ?? response.data);
  });
}
