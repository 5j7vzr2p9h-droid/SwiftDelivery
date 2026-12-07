import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/notification_entity.dart';
import '../../../domain/entities/notifications_page_entity.dart';
import '../../../domain/entities/notifications_read_result_entity.dart';
import '../../../domain/usecases/get_notifications_usecase.dart';
import '../../../domain/usecases/mark_all_notifications_as_read_usecase.dart';
import '../../../domain/usecases/mark_notifications_as_read_usecase.dart';
import 'notifications_state.dart';

/// The rider's notifications page: their list, and marking them as read.
final class NotificationsCubit extends Cubit<NotificationsState>{
  // The backend counts its pages from 1.
  static const int _firstPageIndex = 1, _pageSize = 20;

  final GetNotificationsUsecase _getNotificationsUsecase;
  final MarkNotificationsAsReadUsecase _markNotificationsAsReadUsecase;
  final MarkAllNotificationsAsReadUsecase _markAllNotificationsAsReadUsecase;

  int _nextPageIndex = _firstPageIndex;
  List<NotificationEntity> _notifications = <NotificationEntity>[];
  int _unreadCount = 0;
  bool _hasReachedEnd = false;
  bool _isLoadingMore = false;
  Failure? _loadMoreFailure;
  bool _isMarkingAllAsRead = false;
  /// Those being marked as read, so a second tap doesn't send them again.
  final Set<int> _beingRead = <int>{};
  /// Bumped with every first page request, so the responses of the requests made before it are dropped.
  int _generation = 0;

  NotificationsCubit({
    required this._getNotificationsUsecase,
    required this._markNotificationsAsReadUsecase,
    required this._markAllNotificationsAsReadUsecase
  }): super(const NotificationsInitialState());

  /// Loads the first page, also the retry after a failure.
  Future<void> init() => _loadFirstPage(keepShownNotifications: false);

  /// Re-fetches the first page keeping the shown notifications meanwhile, e.g. on pull to refresh,
  /// or when a new one arrives.
  Future<void> refresh() => _loadFirstPage(keepShownNotifications: true);

  /// Loads the next page. Does nothing while a page is loading or after the last one,
  /// and after a failed attempt unless [retry] is set, so scrolling can't spin on a failing request.
  Future<void> loadMore({bool retry = false}) async{
    if(!_isShowingNotifications || _hasReachedEnd || _isLoadingMore
      || (_loadMoreFailure != null && !retry))
      return;

    final int generation = _generation;
    _isLoadingMore = true;
    _loadMoreFailure = null;
    _emitSuccess();

    final Either<Failure, NotificationsPageEntity> result = await _fetchPage(_nextPageIndex);

    if(isClosed || generation != _generation)
      return;

    _isLoadingMore = false;
    result.fold<void>(
      (Failure failure){
        _loadMoreFailure = failure;
        _emitSuccess();
      },
      _onPageLoaded
    );
  }

  /// Marks it as read once the backend did, so it shows what's really read. Does nothing when it's read already.
  /// A failure leaves it unread, for the next tap to try again.
  Future<void> markAsRead(NotificationEntity notification) async{
    if(notification.isRead || !_beingRead.add(notification.id))
      return;

    final Either<Failure, NotificationsReadResultEntity> result
      = await _markNotificationsAsReadUsecase(<int>[notification.id]);
    _beingRead.remove(notification.id);

    if(isClosed || !_isShowingNotifications) return;

    result.fold<void>(
      (Failure _){},
      (NotificationsReadResultEntity read){
        _notifications = <NotificationEntity>[
          for(final NotificationEntity shown in _notifications)
            shown.id == notification.id ? shown.markedAsRead() : shown
        ];
        _unreadCount = read.unread;
        _emitSuccess();
      }
    );
  }

  /// The pages not loaded yet come read from the backend.
  Future<void> markAllAsRead() async{
    if(!_isShowingNotifications || _isMarkingAllAsRead || _unreadCount == 0)
      return;

    _isMarkingAllAsRead = true;
    _emitSuccess();

    final Either<Failure, NotificationsReadResultEntity> result = await _markAllNotificationsAsReadUsecase();
    _isMarkingAllAsRead = false;

    if(isClosed || !_isShowingNotifications) return;

    result.fold<void>(
      (Failure failure) => _emitSuccess(markAllAsReadFailure: failure),
      (NotificationsReadResultEntity read){
        _notifications = <NotificationEntity>[
          for(final NotificationEntity shown in _notifications) shown.isRead ? shown : shown.markedAsRead()
        ];
        _unreadCount = read.unread;
        _emitSuccess();
      }
    );
  }

  Future<void> _loadFirstPage({required bool keepShownNotifications}) async{
    final int generation = ++_generation;
    final bool isShowingNotifications = keepShownNotifications && _isShowingNotifications;
    if(!isShowingNotifications)
      emit(const NotificationsLoadingState());

    final Either<Failure, NotificationsPageEntity> result = await _fetchPage(_firstPageIndex);

    if(isClosed || generation != _generation)
      return;

    result.fold<void>(
      (Failure failure){
        if(isShowingNotifications)
          _emitSuccess(refreshFailure: failure);
        else
          emit(NotificationsGetFailureState(failure));
      },
      (NotificationsPageEntity page){
        _nextPageIndex = _firstPageIndex;
        _notifications = <NotificationEntity>[];
        // A next page that was loading belongs to the replaced list.
        _isLoadingMore = false;
        _loadMoreFailure = null;
        _onPageLoaded(page);
      }
    );
  }

  Future<Either<Failure, NotificationsPageEntity>> _fetchPage(int pageIndex)
  => _getNotificationsUsecase(pageIndex: pageIndex, pageSize: _pageSize);

  /// Skips the notifications that are already loaded, since a new one arriving between two page requests
  /// shifts the backend's pages, newest first.
  void _onPageLoaded(NotificationsPageEntity page){
    _nextPageIndex++;
    final Set<int> loadedIds = <int>{
      for(final NotificationEntity notification in _notifications) notification.id
    };
    _notifications = <NotificationEntity>[
      ..._notifications,
      ...page.items.where((NotificationEntity notification) => !loadedIds.contains(notification.id))
    ];
    _unreadCount = page.unread;
    _hasReachedEnd = page.items.isEmpty || _notifications.length >= page.count;
    _emitSuccess();
  }

  void _emitSuccess({Failure? refreshFailure, Failure? markAllAsReadFailure})
  => emit(NotificationsGetSuccessState(
      notifications: _notifications,
      unreadCount: _unreadCount,
      hasReachedEnd: _hasReachedEnd,
      isLoadingMore: _isLoadingMore,
      isMarkingAllAsRead: _isMarkingAllAsRead,
      loadMoreFailure: _loadMoreFailure,
      refreshFailure: refreshFailure,
      markAllAsReadFailure: markAllAsReadFailure
    ));

  /// The answer to marking some as read may come while the first page is reloading, e.g. after a failure,
  /// which shows its own loader and brings them as the backend has them.
  bool get _isShowingNotifications => state is NotificationsGetSuccessState;
}
