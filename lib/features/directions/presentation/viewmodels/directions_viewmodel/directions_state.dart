import '../../../../../core/entities/geo_point_entity.dart';
import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/route_entity.dart';

sealed class const DirectionsState();

/// Waiting for the rider's first position.
final class const DirectionsInitialState() extends DirectionsState;

final class const RouteLoadingState() extends DirectionsState;

/// The [route] as it was fetched, and what's left of it from where the rider is now.
final class const RouteGetSuccessState({
  required final RouteEntity route,
  /// Where the customer is: the pinned location, or where Google found the address.
  required final GeoPointEntity destination,
  /// From the rider to the [destination], shrinking as the rider moves on.
  required final List<GeoPointEntity> remainingPoints,
  required final double remainingDistanceInMeters,
  required final int remainingDurationInSeconds,
  required final bool hasArrived
}) extends DirectionsState;

/// Only when there's no route to show, a failed reroute keeps the previous one.
final class const RouteGetFailureState(
  final Failure failure
) extends DirectionsState;
