import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/entities/geo_point_entity.dart';
import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/geo_math.dart';
import '../../../../orders/domain/entities/delivery_address_entity.dart';
import '../../../domain/entities/route_entity.dart';
import '../../../domain/usecases/get_route_usecase.dart';
import 'directions_state.dart';

/// Follows the rider along the route to the customer, fetching a new one when the rider leaves it.
final class DirectionsCubit extends Cubit<DirectionsState>{
  /// Farther than that from the route, the rider took another way. Above the GPS's usual error in the city.
  static const double _offRouteDistanceInMeters = 40.0;
  static const double _arrivalDistanceInMeters = 30.0;

  final GetRouteUsecase _getRouteUsecase;
  final DeliveryAddressEntity _destination;
  /// The least time between two reroutes, as each one is a billed request to Google.
  final Duration _minRerouteInterval;
  GeoPointEntity? _riderPosition;
  /// Where the rider was when the current route was fetched.
  GeoPointEntity? _routeOrigin;
  DateTime? _lastRequestTime;
  bool _isRequesting = false;

  DirectionsCubit(
    this._getRouteUsecase,
    {
      required this._destination,
      this._minRerouteInterval = const Duration(seconds: 10)
    }
  ) : super(const DirectionsInitialState());

  /// Called on each of the rider's positions.
  void onRiderMoved(GeoPointEntity position){
    _riderPosition = position;
    switch(state){
      case DirectionsInitialState():
        _fetchRoute(isFirstRoute: true);
      case RouteGetSuccessState(:final RouteEntity route, :final GeoPointEntity destination):
        _followRoute(route, destination);
      // A failure waits for the rider's retry.
      case RouteLoadingState() || RouteGetFailureState():
        break;
    }
  }

  Future<void> retry() => _fetchRoute(isFirstRoute: true);

  void _followRoute(RouteEntity route, GeoPointEntity destination){
    final GeoPointEntity position = _riderPosition!;
    final PolylineSnap snap = GeoMath.snapToPolyline(position, route.points);
    // The passed part is dropped, so the line starts at the rider.
    final List<GeoPointEntity> remainingPoints = <GeoPointEntity>[
      snap.point,
      ...route.points.skip(snap.segmentIndex + 1)
    ];
    final double remainingDistance = GeoMath.lengthInMeters(remainingPoints);
    final bool hasArrived = GeoMath.distanceInMeters(position, destination) <= _arrivalDistanceInMeters;

    emit(RouteGetSuccessState(
      route: route,
      destination: destination,
      remainingPoints: remainingPoints,
      remainingDistanceInMeters: remainingDistance,
      // Google's time scaled to what's left, close enough without asking Google again.
      remainingDurationInSeconds: route.distanceInMeters == 0.0
        ? 0
        : (route.durationInSeconds * remainingDistance / route.distanceInMeters).round(),
      hasArrived: hasArrived
    ));

    if(!hasArrived && snap.distanceInMeters > _offRouteDistanceInMeters && _hasMovedSinceRouteFetched)
      _fetchRoute(isFirstRoute: false);
  }

  // A route can start away from the rider, e.g. at the nearest road while they're inside a compound,
  // which would otherwise be refetched over and over while they stand there.
  bool get _hasMovedSinceRouteFetched
  => _routeOrigin == null
    || GeoMath.distanceInMeters(_riderPosition!, _routeOrigin!) > _offRouteDistanceInMeters;

  Future<void> _fetchRoute({required bool isFirstRoute}) async{
    final GeoPointEntity? origin = _riderPosition;
    if(origin == null || _isRequesting)
      return;
    if(!isFirstRoute
      && _lastRequestTime != null
      && DateTime.now().difference(_lastRequestTime!) < _minRerouteInterval)
      return;

    _isRequesting = true;
    _lastRequestTime = DateTime.now();
    if(isFirstRoute)
      emit(const RouteLoadingState());

    final Either<Failure, RouteEntity> result = await _getRouteUsecase(
      origin: origin,
      destination: _destination
    );
    _isRequesting = false;

    if(isClosed) return;

    result.fold<void>(
      (Failure failure){
        // A failed reroute keeps the previous route, the next position tries again.
        if(isFirstRoute)
          emit(RouteGetFailureState(failure));
      },
      (RouteEntity route){
        _routeOrigin = origin;
        // Followed from where the rider is now, they kept moving during the request.
        _followRoute(route, _destinationOf(route));
      }
    );
  }

  GeoPointEntity _destinationOf(RouteEntity route)
  => switch(_destination){
    DeliveryAddressEntity(:final double latitude, :final double longitude)
      => GeoPointEntity(latitude: latitude, longitude: longitude),
    _ => route.points.last
  };
}
