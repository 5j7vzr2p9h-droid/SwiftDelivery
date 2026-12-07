
import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/network/request_guard.dart';
import '../../domain/entities/notifications_page_entity.dart';
import '../../domain/entities/notifications_read_result_entity.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_datasource.dart';

final class const NotificationsRepositoryImpl({
  required final RequestGuard _requestGuard,
  required final NotificationsRemoteDatasource _remoteDatasource
}) implements NotificationsRepository{

  @override
  Future<Either<Failure, Unit>> registerDevice(String fid)
  => _requestGuard<Unit>(() => _remoteDatasource.registerDevice(fid));

  @override
  Future<Either<Failure, NotificationsPageEntity>> getNotifications({
    required int pageIndex,
    required int pageSize
  }) => _requestGuard<NotificationsPageEntity>(
    () => _remoteDatasource.getNotifications(pageIndex: pageIndex, pageSize: pageSize)
  );

  @override
  Future<Either<Failure, NotificationsReadResultEntity>> markAsRead(List<int> ids)
  => _requestGuard<NotificationsReadResultEntity>(() => _remoteDatasource.markAsRead(ids));

  @override
  Future<Either<Failure, NotificationsReadResultEntity>> markAllAsRead()
  => _requestGuard<NotificationsReadResultEntity>(_remoteDatasource.markAllAsRead);
}
