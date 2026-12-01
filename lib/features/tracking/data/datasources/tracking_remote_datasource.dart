import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/utils/api_endpoints.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../models/rider_location_model.dart';

abstract interface class TrackingRemoteDatasource{
  Future<Unit> sendLocation(RiderLocationModel location);
}

final class const TrackingRemoteDatasourceImpl(final Dio _dio) implements TrackingRemoteDatasource{

  @override
  Future<Unit> sendLocation(RiderLocationModel location) => ApiErrorHandler.guard<Unit>(() async{
    await _dio.post(ApiEndpoints.riderLocation, data: location.toJson());
    return unit;
  });
}
