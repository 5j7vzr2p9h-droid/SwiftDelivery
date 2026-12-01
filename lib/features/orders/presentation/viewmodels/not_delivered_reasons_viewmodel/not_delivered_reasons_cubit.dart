import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/not_delivered_reason_entity.dart';
import '../../../domain/usecases/get_not_delivered_reasons_usecase.dart';
import 'not_delivered_reasons_state.dart';

final class NotDeliveredReasonsCubit extends Cubit<NotDeliveredReasonsState>{
  final GetNotDeliveredReasonsUsecase _getNotDeliveredReasonsUsecase;

  NotDeliveredReasonsCubit(this._getNotDeliveredReasonsUsecase)
    : super(const NotDeliveredReasonsInitialState());

  /// Loads the reasons, also the retry after a failure.
  Future<void> init() async{
    emit(const NotDeliveredReasonsLoadingState());
    final Either<Failure, List<NotDeliveredReasonEntity>> result = await _getNotDeliveredReasonsUsecase();

    if(isClosed) return;

    result.fold<void>(
      (Failure failure) => emit(NotDeliveredReasonsGetFailureState(failure)),
      (List<NotDeliveredReasonEntity> reasons) => emit(NotDeliveredReasonsGetSuccessState(reasons))
    );
  }
}
