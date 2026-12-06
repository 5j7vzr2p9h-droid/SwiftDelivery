import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';

abstract interface class NotificationsRepository {
  /// Tells the backend to send the rider's notifications to this device's Firebase Installation ID ([fid]).
  Future<Either<Failure, Unit>> registerDevice(String fid);
}
