import 'package:dartz/dartz.dart';

import '../features/auth/data/datasources/auth_remote_datasource.dart';
import 'fake_data_config.dart';

/// Accepts any valid phone and password, nothing is sent anywhere.
final class const FakeAuthRemoteDatasource() implements AuthRemoteDatasource{

  @override
  Future<String> login({
    required String phone,
    required String password
  }) async{
    await simulateLatency();
    return "fake-access-token";
  }

  @override
  Future<Unit> logout() async{
    await simulateLatency();
    return unit;
  }
}
