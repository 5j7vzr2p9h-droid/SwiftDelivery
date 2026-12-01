import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/not_delivered_reason_entity.dart';

sealed class const NotDeliveredReasonsState();

final class const NotDeliveredReasonsInitialState() extends NotDeliveredReasonsState;

final class const NotDeliveredReasonsLoadingState() extends NotDeliveredReasonsState;

final class const NotDeliveredReasonsGetSuccessState(
  final List<NotDeliveredReasonEntity> reasons
) extends NotDeliveredReasonsState;

final class const NotDeliveredReasonsGetFailureState(
  final Failure failure
) extends NotDeliveredReasonsState;
