import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/entities/push_notification_entity.dart';
import 'package:white_label_delivery/core/errors/failures.dart';
import 'package:white_label_delivery/core/services/push_notifications_service.dart';
import 'package:white_label_delivery/features/notifications/domain/entities/notifications_page_entity.dart';
import 'package:white_label_delivery/features/notifications/domain/entities/notifications_read_result_entity.dart';
import 'package:white_label_delivery/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:white_label_delivery/features/notifications/domain/usecases/register_device_usecase.dart';
import 'package:white_label_delivery/features/notifications/presentation/viewmodels/push_notifications_viewmodel/push_notifications_cubit.dart';
import 'package:white_label_delivery/features/notifications/presentation/viewmodels/push_notifications_viewmodel/push_notifications_state.dart';

final class _FakePushNotificationsService implements PushNotificationsService{
  final StreamController<String> registrationsController = StreamController<String>.broadcast();
  final StreamController<PushNotificationEntity> receivedController = StreamController<PushNotificationEntity>.broadcast();
  final StreamController<PushNotificationEntity> openedController = StreamController<PushNotificationEntity>.broadcast();
  String? fid = "first-fid";

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<String?> register() async{
    // Like Firebase, which may report the registration as well.
    if(fid case final String fid)
      registrationsController.add(fid);
    return fid;
  }

  @override
  Stream<String> get registrations => registrationsController.stream;

  @override
  Stream<PushNotificationEntity> get received => receivedController.stream;

  @override
  Stream<PushNotificationEntity> get opened => openedController.stream;

  @override
  bool get isShownWhileOpen => false;

  @override
  Future<void> unregister() async{}
}

final class _FakeNotificationsRepository implements NotificationsRepository{
  final List<String> registered = <String>[];
  bool fails = false;

  @override
  Future<Either<Failure, Unit>> registerDevice(String fid) async{
    registered.add(fid);
    return fails ? const Left<Failure, Unit>(OfflineFailure()) : const Right<Failure, Unit>(unit);
  }

  @override
  Future<Either<Failure, NotificationsPageEntity>> getNotifications({required int pageIndex, required int pageSize})
  => throw UnimplementedError();

  @override
  Future<Either<Failure, NotificationsReadResultEntity>> markAsRead(List<int> ids) => throw UnimplementedError();

  @override
  Future<Either<Failure, NotificationsReadResultEntity>> markAllAsRead() => throw UnimplementedError();
}

const PushNotificationEntity _notification = PushNotificationEntity(title: "طلب جديد", body: null, orderId: 7);

void main(){
  late _FakePushNotificationsService service;
  late _FakeNotificationsRepository repository;
  late PushNotificationsCubit cubit;

  setUp((){
    service = _FakePushNotificationsService();
    repository = _FakeNotificationsRepository();
    cubit = PushNotificationsCubit(
      pushNotificationsService: service,
      registerDeviceUsecase: RegisterDeviceUsecase(repository)
    );
  });

  tearDown(() => cubit.close());

  test("registers the device once, even with the permission refused, then every new id", () async{
    await cubit.start();
    await pumpEventQueue();
    expect(repository.registered, <String>["first-fid"]);

    service.registrationsController.add("second-fid");
    await pumpEventQueue();
    expect(repository.registered, <String>["first-fid", "second-fid"]);
  });

  test("starts once", () async{
    await Future.wait<void>(<Future<void>>[cubit.start(), cubit.start()]);
    await pumpEventQueue();
    expect(repository.registered, <String>["first-fid"]);
  });

  test("sends the id again after it failed", () async{
    repository.fails = true;
    await cubit.start();
    await pumpEventQueue();
    repository.fails = false;

    service.registrationsController.add("first-fid");
    await pumpEventQueue();
    expect(repository.registered.last, "first-fid");
    expect(repository.registered.length, greaterThan(1));
  });

  test("waits for the registration when it couldn't register", () async{
    service.fid = null;
    await cubit.start();
    expect(repository.registered, isEmpty);

    service.registrationsController.add("late-fid");
    await pumpEventQueue();
    expect(repository.registered, <String>["late-fid"]);
  });

  test("registers the device again for the next rider", () async{
    await cubit.start();
    await pumpEventQueue();
    cubit.stop();
    await cubit.start();
    await pumpEventQueue();
    expect(repository.registered, <String>["first-fid", "first-fid"]);
  });

  test("reports the received and the opened notifications", () async{
    await cubit.start();

    service.receivedController.add(_notification);
    await pumpEventQueue();
    expect(cubit.state, isA<PushNotificationReceivedState>());
    expect((cubit.state as PushNotificationReceivedState).notification.orderId, 7);
    expect((cubit.state as PushNotificationReceivedState).isShownBySystem, isFalse);

    service.openedController.add(_notification);
    await pumpEventQueue();
    expect(cubit.state, isA<PushNotificationOpenedState>());
  });

  test("ignores everything once stopped, as after a logout", () async{
    await cubit.start();
    await pumpEventQueue();
    cubit.stop();

    service.registrationsController.add("second-fid");
    service.receivedController.add(_notification);
    await pumpEventQueue();
    expect(repository.registered, <String>["first-fid"]);
    expect(cubit.state, isA<PushNotificationsInitialState>());
  });
}
