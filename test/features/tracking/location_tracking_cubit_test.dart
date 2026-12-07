import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/entities/device_position_entity.dart';
import 'package:white_label_delivery/core/entities/geo_point_entity.dart';
import 'package:white_label_delivery/core/enums/location_access.dart';
import 'package:white_label_delivery/core/errors/failures.dart';
import 'package:white_label_delivery/core/services/location_service.dart';
import 'package:white_label_delivery/features/tracking/domain/repositories/tracking_repository.dart';
import 'package:white_label_delivery/features/tracking/domain/usecases/send_rider_location_usecase.dart';
import 'package:white_label_delivery/features/tracking/presentation/viewmodels/location_tracking_viewmodel/location_tracking_cubit.dart';
import 'package:white_label_delivery/features/tracking/presentation/viewmodels/location_tracking_viewmodel/location_tracking_state.dart';

final class _FakeLocationService implements LocationService{
  final StreamController<DevicePositionEntity> controller = StreamController<DevicePositionEntity>.broadcast();
  LocationAccess access = .granted;
  /// What [accessAfter] reports, the real one telling it from the error.
  LocationAccess? accessAfterFailure;
  /// Whether the dialog gave the missing access.
  bool isResolved = true;
  final List<LocationAccess> resolved = <LocationAccess>[];

  @override
  Future<LocationAccess> requestAccess() async => access;

  @override
  Future<LocationAccess> checkAccess() async => access;

  @override
  Future<LocationAccess> accessAfter(Object error) async => accessAfterFailure ?? access;

  @override
  Stream<DevicePositionEntity> get positions => controller.stream;

  @override
  DevicePositionEntity? get lastPosition => null;

  @override
  Future<bool> resolve(LocationAccess access) async{
    resolved.add(access);
    if(isResolved)
      this.access = .granted;
    return isResolved;
  }
}

final class _FakeTrackingRepository implements TrackingRepository{
  final List<DevicePositionEntity> sent = <DevicePositionEntity>[];

  @override
  Future<Either<Failure, Unit>> sendLocation(DevicePositionEntity position) async{
    sent.add(position);
    return const Right<Failure, Unit>(unit);
  }
}

DevicePositionEntity _position(double latitude) => DevicePositionEntity(
  point: GeoPointEntity(latitude: latitude, longitude: 31.0),
  heading: null,
  speed: 0.0,
  accuracy: 5.0,
  timestamp: DateTime(2026)
);

void main(){
  late _FakeLocationService locationService;
  late _FakeTrackingRepository repository;
  late LocationTrackingCubit cubit;

  setUp((){
    locationService = _FakeLocationService();
    repository = _FakeTrackingRepository();
    cubit = LocationTrackingCubit(
      locationService: locationService,
      sendRiderLocationUsecase: SendRiderLocationUsecase(repository)
    );
  });

  tearDown(() => cubit.close());

  test("sends the first position right away, then the latest one each interval", (){
    fakeAsync((FakeAsync async){
      cubit.start();
      async.flushMicrotasks();
      expect(cubit.state, isA<LocationTrackingActiveState>());

      locationService.controller.add(_position(30.0));
      async.flushMicrotasks();
      expect(repository.sent.map((DevicePositionEntity position) => position.point.latitude), <double>[30.0]);

      locationService.controller..add(_position(30.1))..add(_position(30.2));
      async.elapse(LocationTrackingCubit.sendInterval);
      expect(repository.sent.map((DevicePositionEntity position) => position.point.latitude), <double>[30.0, 30.2]);

      // Still sent while standing still, so the dispatch knows the rider is online.
      async.elapse(LocationTrackingCubit.sendInterval);
      expect(repository.sent.length, 3);
    });
  });

  test("waits for the access the rider refused", () async{
    locationService.access = .deniedForever;
    await cubit.start();
    expect(cubit.state, isA<LocationTrackingUnavailableState>());
    expect((cubit.state as LocationTrackingUnavailableState).access, LocationAccess.deniedForever);
  });

  test("stops when the device can't locate itself anymore", () async{
    await cubit.start();
    locationService.access = .serviceDisabled;
    locationService.controller.addError(Exception());
    await pumpEventQueue();
    expect((cubit.state as LocationTrackingUnavailableState).access, LocationAccess.serviceDisabled);
  });

  test("tells Google Location Accuracy apart from the location being off", () async{
    await cubit.start();
    locationService.accessAfterFailure = .accuracyDisabled;
    locationService.controller.addError(Exception());
    await pumpEventQueue();
    expect((cubit.state as LocationTrackingUnavailableState).access, LocationAccess.accuracyDisabled);
  });

  test("starts again once the dialog turned the location on", () async{
    locationService.access = .serviceDisabled;
    await cubit.start();
    await cubit.fix();
    expect(locationService.resolved, <LocationAccess>[.serviceDisabled]);
    expect(cubit.state, isA<LocationTrackingActiveState>());
  });

  test("keeps waiting when the rider declined the dialog", () async{
    locationService..access = .serviceDisabled..isResolved = false;
    await cubit.start();
    await cubit.fix();
    expect((cubit.state as LocationTrackingUnavailableState).access, LocationAccess.serviceDisabled);
  });
}
