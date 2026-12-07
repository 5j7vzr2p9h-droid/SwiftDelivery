import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/notifications_page_entity.dart';
import '../entities/notifications_read_result_entity.dart';

abstract interface class NotificationsRepository {
  /// Tells the backend to send the rider's notifications to this device's Firebase Installation ID ([fid]).
  Future<Either<Failure, Unit>> registerDevice(String fid);

  /// The rider's notifications, newest first. [pageIndex] starts at 1.
  Future<Either<Failure, NotificationsPageEntity>> getNotifications({
    required int pageIndex,
    required int pageSize
  });

  /// Marks the rider's notifications with these [ids] as read.
  Future<Either<Failure, NotificationsReadResultEntity>> markAsRead(List<int> ids);

  /// Marks every notification of the rider as read.
  Future<Either<Failure, NotificationsReadResultEntity>> markAllAsRead();
}
