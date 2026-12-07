import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/errors/failures.dart';
import 'package:white_label_delivery/features/notifications/domain/entities/notification_entity.dart';
import 'package:white_label_delivery/features/notifications/domain/entities/notifications_page_entity.dart';
import 'package:white_label_delivery/features/notifications/domain/entities/notifications_read_result_entity.dart';
import 'package:white_label_delivery/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:white_label_delivery/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:white_label_delivery/features/notifications/presentation/viewmodels/unread_notifications_count_viewmodel/unread_notifications_count_cubit.dart';

/// Answers each page request when told to, with the unread count the backend had then.
final class _FakeNotificationsRepository implements NotificationsRepository{
  final List<Completer<Either<Failure, NotificationsPageEntity>>> pending
    = <Completer<Either<Failure, NotificationsPageEntity>>>[];
  final List<int> requestedPageSizes = <int>[];

  void answer(int index, int unread)
  => pending[index].complete(Right<Failure, NotificationsPageEntity>(NotificationsPageEntity(
      pageIndex: 1,
      pageSize: 1,
      count: unread,
      items: const <NotificationEntity>[],
      unread: unread
    )));

  void fail(int index) => pending[index].complete(const Left<Failure, NotificationsPageEntity>(OfflineFailure()));

  @override
  Future<Either<Failure, NotificationsPageEntity>> getNotifications({required int pageIndex, required int pageSize}){
    requestedPageSizes.add(pageSize);
    final Completer<Either<Failure, NotificationsPageEntity>> completer = Completer<Either<Failure, NotificationsPageEntity>>();
    pending.add(completer);
    return completer.future;
  }

  @override
  Future<Either<Failure, Unit>> registerDevice(String fid) => throw UnimplementedError();

  @override
  Future<Either<Failure, NotificationsReadResultEntity>> markAsRead(List<int> ids) => throw UnimplementedError();

  @override
  Future<Either<Failure, NotificationsReadResultEntity>> markAllAsRead() => throw UnimplementedError();
}

void main(){
  late _FakeNotificationsRepository repository;
  late UnreadNotificationsCountCubit cubit;

  setUp((){
    repository = _FakeNotificationsRepository();
    cubit = UnreadNotificationsCountCubit(GetNotificationsUsecase(repository));
  });

  tearDown(() => cubit.close());

  test("shows the backend's unread count, asking for the smallest page", () async{
    expect(cubit.state, 0);

    final Future<void> refresh = cubit.refresh();
    repository.answer(0, 3);
    await refresh;

    expect(cubit.state, 3);
    expect(repository.requestedPageSizes, <int>[1]);
  });

  test("keeps the shown count when the refresh fails", () async{
    final Future<void> first = cubit.refresh();
    repository.answer(0, 2);
    await first;

    final Future<void> second = cubit.refresh();
    repository.fail(1);
    await second;

    expect(cubit.state, 2);
  });

  test("drops an older answer arriving after a newer one", () async{
    final Future<void> older = cubit.refresh();
    final Future<void> newer = cubit.refresh();
    repository.answer(1, 5);
    await newer;
    repository.answer(0, 4);
    await older;

    expect(cubit.state, 5);
  });
}
