import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/notifications_read_result_entity.dart';
import '../repositories/notifications_repository.dart';

final class const MarkAllNotificationsAsReadUsecase(final NotificationsRepository _repository) {

  Future<Either<Failure, NotificationsReadResultEntity>> call() => _repository.markAllAsRead();
}
