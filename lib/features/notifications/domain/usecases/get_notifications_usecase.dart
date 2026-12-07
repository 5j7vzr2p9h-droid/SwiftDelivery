import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/notifications_page_entity.dart';
import '../repositories/notifications_repository.dart';

final class const GetNotificationsUsecase(final NotificationsRepository _repository) {

  Future<Either<Failure, NotificationsPageEntity>> call({
    required int pageIndex,
    required int pageSize
  }) => _repository.getNotifications(pageIndex: pageIndex, pageSize: pageSize);
}
