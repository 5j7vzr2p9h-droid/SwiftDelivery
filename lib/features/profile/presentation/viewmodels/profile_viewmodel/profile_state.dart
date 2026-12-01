import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/rider_entity.dart';

sealed class const ProfileState();

final class const ProfileInitialState() extends ProfileState;

final class const ProfileLoadingState() extends ProfileState;

final class const ProfileGetSuccessState(final RiderEntity rider) extends ProfileState;

final class const ProfileGetFailureState(final Failure failure) extends ProfileState;
