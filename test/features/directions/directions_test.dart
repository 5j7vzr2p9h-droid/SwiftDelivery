import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/entities/geo_point_entity.dart';
import 'package:white_label_delivery/core/errors/failures.dart';
import 'package:white_label_delivery/core/utils/geo_math.dart';
import 'package:white_label_delivery/features/directions/data/models/route_model.dart';
import 'package:white_label_delivery/features/directions/domain/entities/route_entity.dart';
import 'package:white_label_delivery/features/directions/domain/repositories/directions_repository.dart';
import 'package:white_label_delivery/features/directions/domain/usecases/get_route_usecase.dart';
import 'package:white_label_delivery/features/directions/presentation/viewmodels/directions_viewmodel/directions_cubit.dart';
import 'package:white_label_delivery/features/directions/presentation/viewmodels/directions_viewmodel/directions_state.dart';
import 'package:white_label_delivery/features/orders/domain/entities/delivery_address_entity.dart';

/// A straight street northwards, about 1.1 km long.
const RouteEntity _route = RouteEntity(
  points: <GeoPointEntity>[
    GeoPointEntity(latitude: 30.000, longitude: 31.000),
    GeoPointEntity(latitude: 30.005, longitude: 31.000),
    GeoPointEntity(latitude: 30.010, longitude: 31.000)
  ],
  distanceInMeters: 1112.0,
  durationInSeconds: 600
);

const DeliveryAddressEntity _destination = DeliveryAddressEntity(
  description: "",
  latitude: 30.010,
  longitude: 31.000
);

final class _FakeDirectionsRepository implements DirectionsRepository{
  int requestsCount = 0;
  Either<Failure, RouteEntity> result = const Right<Failure, RouteEntity>(_route);

  @override
  Future<Either<Failure, RouteEntity>> getRoute({
    required GeoPointEntity origin,
    required DeliveryAddressEntity destination
  }) async{
    requestsCount++;
    return result;
  }
}

void main(){
  test("decodes Google's encoded polyline", (){
    final RouteModel route = RouteModel.fromJson(<String, dynamic>{
      // Google's own example, see the polyline algorithm's page.
      "polyline": <String, String>{"encodedPolyline": "_p~iF~ps|U_ulLnnqC_mqNvxq`@"},
      "distanceMeters": 1200,
      "duration": "754s"
    })!;
    expect(
      route.points.map((GeoPointEntity point) => (point.latitude, point.longitude)).toList(),
      <(double, double)>[(38.5, -120.2), (40.7, -120.95), (43.252, -126.453)]
    );
    expect(route.distanceInMeters, 1200.0);
    expect(route.durationInSeconds, 754);
  });

  test("a route without a path isn't followed", (){
    expect(RouteModel.fromJson(<String, dynamic>{"distanceMeters": 1200}), isNull);
  });

  test("snaps a point to the nearest segment of the polyline", (){
    // About 50 m east of the street's middle.
    final PolylineSnap snap = GeoMath.snapToPolyline(
      const GeoPointEntity(latitude: 30.007, longitude: 31.00052),
      _route.points
    );
    expect(snap.segmentIndex, 1);
    expect(snap.point.latitude, closeTo(30.007, 1e-6));
    expect(snap.point.longitude, closeTo(31.000, 1e-6));
    expect(snap.distanceInMeters, closeTo(50.0, 1.0));
  });

  group("DirectionsCubit", (){
    late _FakeDirectionsRepository repository;
    late DirectionsCubit cubit;

    setUp((){
      repository = _FakeDirectionsRepository();
      cubit = DirectionsCubit(GetRouteUsecase(repository), destination: _destination);
    });

    tearDown(() => cubit.close());

    test("trims the passed part of the route while the rider stays on it", () async{
      cubit.onRiderMoved(_route.points.first);
      await pumpEventQueue();
      cubit.onRiderMoved(const GeoPointEntity(latitude: 30.007, longitude: 31.0001));

      final RouteGetSuccessState state = cubit.state as RouteGetSuccessState;
      expect(repository.requestsCount, 1);
      expect(state.remainingPoints.length, 2);
      expect(state.remainingPoints.first.latitude, closeTo(30.007, 1e-6));
      expect(state.remainingDistanceInMeters, closeTo(333.6, 1.0));
      expect(state.remainingDurationInSeconds, closeTo(180, 1));
      expect(state.hasArrived, isFalse);
    });

    test("fetches a new route once the rider leaves it", () async{
      final DirectionsCubit cubit = DirectionsCubit(
        GetRouteUsecase(repository),
        destination: _destination,
        minRerouteInterval: Duration.zero
      );
      cubit.onRiderMoved(_route.points.first);
      await pumpEventQueue();
      cubit.onRiderMoved(const GeoPointEntity(latitude: 30.003, longitude: 31.002));
      await pumpEventQueue();
      expect(repository.requestsCount, 2);
      await cubit.close();
    });

    test("doesn't refetch a route that starts away from a rider standing still", () async{
      final DirectionsCubit cubit = DirectionsCubit(
        GetRouteUsecase(repository),
        destination: _destination,
        minRerouteInterval: Duration.zero
      );
      addTearDown(cubit.close);
      // About 100 m off the street, e.g. inside a compound.
      const GeoPointEntity insideCompound = GeoPointEntity(latitude: 30.0, longitude: 31.00104);
      cubit.onRiderMoved(insideCompound);
      await pumpEventQueue();
      cubit.onRiderMoved(insideCompound);
      await pumpEventQueue();
      expect(repository.requestsCount, 1);
    });

    test("doesn't reroute again before the interval", () async{
      cubit.onRiderMoved(_route.points.first);
      await pumpEventQueue();
      cubit.onRiderMoved(const GeoPointEntity(latitude: 30.003, longitude: 31.002));
      await pumpEventQueue();
      expect(repository.requestsCount, 1);
    });

    test("arrives near the customer", () async{
      cubit.onRiderMoved(_route.points.first);
      await pumpEventQueue();
      cubit.onRiderMoved(const GeoPointEntity(latitude: 30.0099, longitude: 31.000));
      expect((cubit.state as RouteGetSuccessState).hasArrived, isTrue);
    });

    test("keeps the previous route when a reroute fails", () async{
      final DirectionsCubit cubit = DirectionsCubit(
        GetRouteUsecase(repository),
        destination: _destination,
        minRerouteInterval: Duration.zero
      );
      addTearDown(cubit.close);
      cubit.onRiderMoved(_route.points.first);
      await pumpEventQueue();
      repository.result = const Left<Failure, RouteEntity>(OfflineFailure());
      cubit.onRiderMoved(const GeoPointEntity(latitude: 30.003, longitude: 31.002));
      await pumpEventQueue();
      expect(repository.requestsCount, 2);
      expect(cubit.state, isA<RouteGetSuccessState>());
    });

    test("shows the first route's failure", () async{
      repository.result = const Left<Failure, RouteEntity>(OfflineFailure());
      cubit.onRiderMoved(_route.points.first);
      await pumpEventQueue();
      expect(cubit.state, isA<RouteGetFailureState>());
    });
  });
}
