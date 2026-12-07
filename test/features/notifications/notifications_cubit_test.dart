import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/errors/failures.dart';
import 'package:white_label_delivery/features/notifications/data/models/notifications_page_model.dart';
import 'package:white_label_delivery/features/notifications/data/models/notifications_read_result_model.dart';
import 'package:white_label_delivery/features/notifications/domain/entities/notification_entity.dart';
import 'package:white_label_delivery/features/notifications/domain/entities/notifications_page_entity.dart';
import 'package:white_label_delivery/features/notifications/domain/entities/notifications_read_result_entity.dart';
import 'package:white_label_delivery/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:white_label_delivery/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:white_label_delivery/features/notifications/domain/usecases/mark_all_notifications_as_read_usecase.dart';
import 'package:white_label_delivery/features/notifications/domain/usecases/mark_notifications_as_read_usecase.dart';
import 'package:white_label_delivery/features/notifications/presentation/viewmodels/notifications_viewmodel/notifications_cubit.dart';
import 'package:white_label_delivery/features/notifications/presentation/viewmodels/notifications_viewmodel/notifications_state.dart';

NotificationEntity _notification(int id, {bool isRead = false}) => NotificationEntity(
  id: id,
  eventType: "assigned",
  orderId: id * 10,
  title: "طلب جديد",
  body: "تم تعيين الطلب لك.",
  createdAt: null,
  isRead: isRead
);

/// The backend's notifications, newest first, served in pages of the cubit's size.
final class _FakeNotificationsRepository implements NotificationsRepository{
  List<NotificationEntity> stored = <NotificationEntity>[];
  final List<int> requestedPages = <int>[];
  final List<List<int>> readIds = <List<int>>[];
  bool fails = false;

  int get _unread => stored.where((NotificationEntity notification) => !notification.isRead).length;

  Either<Failure, T> _answer<T>(T Function() value)
  => fails ? Left<Failure, T>(const OfflineFailure()) : Right<Failure, T>(value());

  @override
  Future<Either<Failure, Unit>> registerDevice(String fid) async => const Right<Failure, Unit>(unit);

  @override
  Future<Either<Failure, NotificationsPageEntity>> getNotifications({required int pageIndex, required int pageSize}) async{
    requestedPages.add(pageIndex);
    return _answer<NotificationsPageEntity>(() => NotificationsPageEntity(
      pageIndex: pageIndex,
      pageSize: pageSize,
      count: stored.length,
      items: stored.skip((pageIndex - 1) * pageSize).take(pageSize).toList(),
      unread: _unread
    ));
  }

  @override
  Future<Either<Failure, NotificationsReadResultEntity>> markAsRead(List<int> ids) async{
    readIds.add(ids);
    return _answer<NotificationsReadResultEntity>((){
      stored = <NotificationEntity>[
        for(final NotificationEntity notification in stored)
          ids.contains(notification.id) ? notification.markedAsRead() : notification
      ];
      return NotificationsReadResultEntity(marked: ids.length, unread: _unread);
    });
  }

  @override
  Future<Either<Failure, NotificationsReadResultEntity>> markAllAsRead() async
  => _answer<NotificationsReadResultEntity>((){
    final int marked = _unread;
    stored = <NotificationEntity>[for(final NotificationEntity notification in stored) notification.markedAsRead()];
    return NotificationsReadResultEntity(marked: marked, unread: 0);
  });
}

void main(){
  test("reads the backend's answers", (){
    final NotificationsPageModel page = NotificationsPageModel.fromJson(<String, dynamic>{
      "items": <Map<String, dynamic>>[<String, dynamic>{
        "id": 6,
        "eventType": "assigned",
        "orderId": 7,
        "title": "طلب جديد",
        "body": "تم تعيين الطلب E777 لك.",
        "createdAt": "2026-12-07T09:30:00",
        "isRead": false,
        "readAt": null
      }],
      "total": 1,
      "pageIndex": 1,
      "pageSize": 20,
      "unread": 1
    });
    expect(page.unread, 1);
    expect(page.count, 1);
    final NotificationEntity notification = page.items.single;
    expect(notification.id, 6);
    expect(notification.orderId, 7);
    expect(notification.isRead, isFalse);
    // The backend's time is UTC even without the "Z".
    expect(notification.createdAt, DateTime.utc(2026, 12, 7, 9, 30).toLocal());

    final NotificationsReadResultModel read = NotificationsReadResultModel.fromJson(<String, dynamic>{"marked": 1, "unread": 0});
    expect(read.marked, 1);
    expect(read.unread, 0);
  });

  group("the notifications page", (){
    late _FakeNotificationsRepository repository;
    late NotificationsCubit cubit;

    NotificationsGetSuccessState shown() => cubit.state as NotificationsGetSuccessState;

    setUp((){
      repository = _FakeNotificationsRepository()
        ..stored = <NotificationEntity>[
          for(int id = 30; id > 0; id--) _notification(id, isRead: id <= 5)
        ];
      cubit = NotificationsCubit(
        getNotificationsUsecase: GetNotificationsUsecase(repository),
        markNotificationsAsReadUsecase: MarkNotificationsAsReadUsecase(repository),
        markAllNotificationsAsReadUsecase: MarkAllNotificationsAsReadUsecase(repository)
      );
    });

    tearDown(() => cubit.close());

    test("loads the pages until the last one, skipping those a new one pushed down", () async{
      await cubit.init();
      expect(shown().notifications.length, 20);
      expect(shown().unreadCount, 25);
      expect(shown().hasReachedEnd, isFalse);

      // A new one arrives, so the second page starts with the first page's last one.
      repository.stored = <NotificationEntity>[_notification(31), ...repository.stored];
      await cubit.loadMore();
      expect(shown().notifications.map((NotificationEntity notification) => notification.id).toSet().length,
        shown().notifications.length);
      expect(shown().notifications.length, 30);

      await cubit.loadMore();
      expect(shown().hasReachedEnd, isTrue);
      await cubit.loadMore();
      expect(repository.requestedPages, <int>[1, 2, 3]);
    });

    test("marks one as read once, taking the backend's count", () async{
      await cubit.init();
      final NotificationEntity first = shown().notifications.first;

      await Future.wait<void>(<Future<void>>[cubit.markAsRead(first), cubit.markAsRead(first)]);
      expect(repository.readIds, <List<int>>[<int>[first.id]]);
      expect(shown().notifications.first.isRead, isTrue);
      expect(shown().unreadCount, 24);

      await cubit.markAsRead(shown().notifications.first);
      expect(repository.readIds.length, 1);
    });

    test("leaves it unread when marking it fails", () async{
      await cubit.init();
      repository.fails = true;
      await cubit.markAsRead(shown().notifications.first);
      expect(shown().notifications.first.isRead, isFalse);
      expect(shown().unreadCount, 25);
    });

    test("marks them all as read", () async{
      await cubit.init();
      await cubit.markAllAsRead();
      expect(shown().notifications.every((NotificationEntity notification) => notification.isRead), isTrue);
      expect(shown().unreadCount, 0);
      expect(shown().isMarkingAllAsRead, isFalse);
    });

    test("reports the failure to mark them all as read, keeping them unread", () async{
      await cubit.init();
      repository.fails = true;
      await cubit.markAllAsRead();
      expect(shown().markAllAsReadFailure, isA<OfflineFailure>());
      expect(shown().unreadCount, 25);
      expect(shown().notifications.first.isRead, isFalse);
    });

    test("keeps the shown ones when the refresh fails", () async{
      await cubit.init();
      repository.fails = true;
      await cubit.refresh();
      expect(shown().refreshFailure, isA<OfflineFailure>());
      expect(shown().notifications.length, 20);
    });

    test("shows the failure of the first page", () async{
      repository.fails = true;
      await cubit.init();
      expect(cubit.state, isA<NotificationsGetFailureState>());
    });
  });
}
