import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/notifications_page_entity.dart';
import '../../../domain/usecases/get_notifications_usecase.dart';

/// The bell's count: the rider's unread notifications, as the backend counts them.
/// Re-fetched whenever one may have arrived or been read, e.g. on a push notification.
final class UnreadNotificationsCountCubit extends Cubit<int>{
  // The count comes with any page, so the smallest one is asked for.
  static const int _firstPageIndex = 1, _pageSize = 1;

  final GetNotificationsUsecase _getNotificationsUsecase;
  /// Bumped with every request, so an older answer arriving last doesn't replace a newer count.
  int _generation = 0;

  UnreadNotificationsCountCubit(this._getNotificationsUsecase): super(0);

  /// A failure keeps the shown count, for the next refresh to correct.
  Future<void> refresh() async{
    final int generation = ++_generation;
    final Either<Failure, NotificationsPageEntity> result
      = await _getNotificationsUsecase(pageIndex: _firstPageIndex, pageSize: _pageSize);

    if(isClosed || generation != _generation)
      return;

    result.fold<void>(
      (Failure _){},
      (NotificationsPageEntity page) => emit(page.unread)
    );
  }
}
