import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../features/tracking/data/datasources/tracking_remote_datasource.dart';
import '../features/tracking/data/models/rider_location_model.dart';
import 'fake_data_config.dart';

final class const FakeTrackingRemoteDatasource() implements TrackingRemoteDatasource{

  @override
  Future<Unit> sendLocation(RiderLocationModel location) async{
    await simulateLatency();
    // Logged, so the sending can be followed in the console until the server receives it.
    debugPrint("Rider location sent: ${location.toJson()}");
    return unit;
  }
}
