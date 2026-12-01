import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/errors/exceptions.dart';
import 'package:white_label_delivery/core/errors/failures.dart';
import 'package:white_label_delivery/core/network/request_guard.dart';
import 'package:white_label_delivery/core/services/network_info.dart';

final class const _FakeNetworkInfo(final bool _isConnected) implements NetworkInfo{
  @override
  Future<bool> get isDeviceConnected async => _isConnected;
}

void main(){
  test("returns the request's result when it succeeds", () async{
    final Either<Failure, int> result = await const RequestGuardImpl(_FakeNetworkInfo(true))<int>(() async => 7);
    expect(result, const Right<Failure, int>(7));
  });

  test("doesn't send the request while offline", () async{
    bool isSent = false;
    final Either<Failure, int> result = await const RequestGuardImpl(_FakeNetworkInfo(false))<int>(() async{
      isSent = true;
      return 7;
    });
    expect(isSent, isFalse);
    expect(result.fold((Failure failure) => failure, (int _) => null), isA<OfflineFailure>());
  });

  test("maps the datasource's exceptions to failures", () async{
    const RequestGuard guard = RequestGuardImpl(_FakeNetworkInfo(true));

    final Failure? serverFailure = (await guard<int>(() => throw const ServerException("wrong", code: "E1")))
      .fold((Failure failure) => failure, (int _) => null);
    expect(serverFailure, isA<ServerFailure>()
      .having((ServerFailure failure) => failure.message, "message", "wrong")
      .having((ServerFailure failure) => failure.code, "code", "E1"));

    expect(
      (await guard<int>(() => throw const OfflineException())).fold((Failure failure) => failure, (int _) => null),
      isA<OfflineFailure>()
    );
    expect(
      (await guard<int>(() => throw StateError("unexpected"))).fold((Failure failure) => failure, (int _) => null),
      isA<UnknownFailure>()
    );
  });
}
