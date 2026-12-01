import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/rider_entity.dart';
import '../../../domain/usecases/get_profile_usecase.dart';
import 'profile_state.dart';

final class ProfileCubit extends Cubit<ProfileState>{
  final GetProfileUsecase _getProfileUsecase;

  ProfileCubit(this._getProfileUsecase): super(const ProfileInitialState());

  /// Loads the profile, also the retry after a failure and the refresh, which keeps the shown one meanwhile.
  Future<void> init() async{
    if(state is! ProfileGetSuccessState)
      emit(const ProfileLoadingState());

    final Either<Failure, RiderEntity> result = await _getProfileUsecase();

    if(isClosed) return;

    result.fold<void>(
      (Failure failure){
        if(state is! ProfileGetSuccessState)
          emit(ProfileGetFailureState(failure));
      },
      (RiderEntity rider) => emit(ProfileGetSuccessState(rider))
    );
  }
}
