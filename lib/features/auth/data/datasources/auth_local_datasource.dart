import 'package:dartz/dartz.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/constants/cache_keys.dart';

abstract interface class AuthLocalDatasource{
  /// The token of the rider who asked to be remembered, null otherwise.
  Future<String?> get accessToken;
  Future<Unit> saveAccessToken(String accessToken);
  Future<Unit> clear();
}

final class const AuthLocalDatasourceImpl(final FlutterSecureStorage _secureStorage) implements AuthLocalDatasource{

  @override
  Future<String?> get accessToken => _secureStorage.read(key: CacheKeys.accessToken);

  @override
  Future<Unit> saveAccessToken(String accessToken) async{
    await _secureStorage.write(key: CacheKeys.accessToken, value: accessToken);
    return unit;
  }

  @override
  Future<Unit> clear() async{
    await _secureStorage.delete(key: CacheKeys.accessToken);
    return unit;
  }
}
