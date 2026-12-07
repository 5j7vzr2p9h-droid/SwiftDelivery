import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/routing/routes.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/failure_message.dart';
import '../../../../core/utils/snack_bar_message.dart';
import '../../../../core/widgets/empty_data_placeholder.dart';
import '../../../../core/widgets/failure_place_holder.dart';
import '../../../../core/widgets/load_more_footer.dart';
import '../../domain/entities/notification_entity.dart';
import '../viewmodels/notifications_viewmodel/notifications_cubit.dart';
import '../viewmodels/notifications_viewmodel/notifications_state.dart';
import '../viewmodels/push_notifications_viewmodel/push_notifications_cubit.dart';
import '../viewmodels/push_notifications_viewmodel/push_notifications_state.dart';
import '../widgets/notification_tile.dart';

/// The rider's notifications, newest first. Opened from the bell.
final class const NotificationsPage({super.key}) extends StatelessWidget {
  static const double _loadMoreThreshold = 300.0;

  /// Opening one reads it, and shows its order when it's about one.
  void _onNotificationTap(BuildContext context, NotificationEntity notification){
    context.read<NotificationsCubit>().markAsRead(notification);
    if(notification.orderId case final int orderId)
      Navigator.pushNamed<void>(context, Routes.orderDetails, arguments: orderId);
  }

  bool _onScroll(BuildContext context, ScrollNotification notification){
    if(notification.metrics.extentAfter < _loadMoreThreshold)
      context.read<NotificationsCubit>().loadMore();
    return false;
  }

  /// The failures that leave the list shown.
  void _onStateChanged(BuildContext context, NotificationsState state){
    if(state case NotificationsGetSuccessState(:final Failure? refreshFailure, :final Failure? markAllAsReadFailure))
      if((refreshFailure ?? markAllAsReadFailure) case final Failure failure)
        SnackBarMessage.showErrorMessage(context, failure.mapFailureToMessage(context));
  }

  @override
  BlocListener<PushNotificationsCubit, PushNotificationsState> build(BuildContext context)
  => BlocListener<PushNotificationsCubit, PushNotificationsState>(
    // A new one arrived while the list is open.
    listenWhen: (PushNotificationsState _, PushNotificationsState current) => current is PushNotificationReceivedState,
    listener: (BuildContext context, PushNotificationsState _) => context.read<NotificationsCubit>().refresh(),
    child: Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.notifications),
        actions: const <Widget>[_MarkAllAsReadButton()]
      ),
      body: RefreshIndicator(
        onRefresh: context.read<NotificationsCubit>().refresh,
        child: NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification notification) => _onScroll(context, notification),
          child: CustomScrollView(
            // So it can always be pulled to refresh, even when the notifications don't fill it.
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.all(pageContentPadding),
                sliver: BlocConsumer<NotificationsCubit, NotificationsState>(
                  listener: _onStateChanged,
                  builder: (BuildContext context, NotificationsState state)
                  => switch(state){
                    NotificationsInitialState() || NotificationsLoadingState() => const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator())
                    ),
                    NotificationsGetFailureState(:final Failure failure) => SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: FailurePlaceHolder(
                          failure: failure,
                          onRetry: context.read<NotificationsCubit>().init
                        )
                      )
                    ),
                    NotificationsGetSuccessState(:final List<NotificationEntity> notifications)
                      when notifications.isEmpty => SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: EmptyDataPlaceholder(
                          iconData: Icons.notifications_off_outlined,
                          title: context.l10n.noNotifications,
                          description: context.l10n.noNotificationsDescription
                        )
                      )
                    ),
                    NotificationsGetSuccessState(:final List<NotificationEntity> notifications) => SliverList.separated(
                      // The footer, while there's a next page.
                      itemCount: notifications.length + (state.hasReachedEnd ? 0 : 1),
                      separatorBuilder: (BuildContext context, int _) => const SizedBox(height: defaultItemsSeparator),
                      itemBuilder: (BuildContext context, int index)
                      => index < notifications.length
                        ? NotificationTile(
                          notifications[index],
                          onTap: () => _onNotificationTap(context, notifications[index])
                        )
                        : LoadMoreFooter(
                          failure: state.loadMoreFailure,
                          onRetry: () => context.read<NotificationsCubit>().loadMore(retry: true)
                        )
                    )
                  }
                )
              )
            ]
          )
        )
      )
    )
  );
}

/// Shown while some are unread.
final class const _MarkAllAsReadButton() extends StatelessWidget {

  @override
  BlocBuilder<NotificationsCubit, NotificationsState> build(BuildContext context)
  => BlocBuilder<NotificationsCubit, NotificationsState>(
    builder: (BuildContext context, NotificationsState state)
    => switch(state){
      NotificationsGetSuccessState(:final int unreadCount, :final bool isMarkingAllAsRead) when unreadCount > 0 => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8.0),
        child: TextButton.icon(
          onPressed: isMarkingAllAsRead ? null : context.read<NotificationsCubit>().markAllAsRead,
          icon: isMarkingAllAsRead
            ? const SizedBox.square(dimension: 18.0, child: CircularProgressIndicator(strokeWidth: 2.0))
            : const Icon(Icons.done_all_rounded),
          label: Text(context.l10n.markAllAsRead)
        )
      ),
      _ => const SizedBox.shrink()
    }
  );
}
