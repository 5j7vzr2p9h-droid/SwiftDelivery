import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/routing/routes.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../notifications/presentation/viewmodels/unread_notifications_count_viewmodel/unread_notifications_count_cubit.dart';
import '../../../profile/domain/entities/rider_entity.dart';
import '../../../profile/presentation/viewmodels/profile_viewmodel/profile_cubit.dart';
import '../../../profile/presentation/viewmodels/profile_viewmodel/profile_state.dart';
import '../viewmodels/orders_statistics_viewmodel/orders_statistics_cubit.dart';
import '../viewmodels/orders_viewmodel/orders_cubit.dart';

/// Greets the rider on the primary colored top of the orders.
final class const RiderHeader({super.key}) extends StatelessWidget {

  @override
  BlocBuilder<ProfileCubit, ProfileState> build(BuildContext context)
  => BlocBuilder<ProfileCubit, ProfileState>(
    builder: (BuildContext context, ProfileState state){
      final RiderEntity? rider = switch(state){
        ProfileGetSuccessState(:final RiderEntity rider) => rider,
        _ => null
      };
      final Color onPrimary = Theme.of(context).colorScheme.onPrimary;
      return Row(
        spacing: 12.0,
        children: <Widget>[
          _RiderAvatar(rider?.imageUrl),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              spacing: 2.0,
              children: <Widget>[
                Text(
                  rider == null ? '' : context.l10n.greeting(rider.firstName),
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: TextStyles.font20Weight700.copyWith(color: onPrimary)
                ),
                Text(
                  context.l10n.deliveryRider,
                  style: TextStyles.font14Weight400.copyWith(color: onPrimary.withValues(alpha: 0.8))
                )
              ]
            )
          ),
          const _NotificationsBell()
        ]
      );
    }
  );
}

final class const _RiderAvatar(final String? _imageUrl) extends StatelessWidget {

  @override
  DecoratedBox build(BuildContext context)
  => DecoratedBox(
    decoration: const ShapeDecoration(
      shape: CircleBorder(side: BorderSide(color: Colors.white, width: 2.5))
    ),
    child: CircleAvatar(
      radius: 28.0,
      backgroundColor: Colors.white,
      foregroundImage: _imageUrl == null ? null : NetworkImage(_imageUrl),
      // Shown until the image loads, or if it fails.
      child: Icon(Icons.person_rounded, size: 32.0, color: Theme.of(context).colorScheme.primary)
    )
  );
}

/// Opens the notifications. Its count follows [UnreadNotificationsCountCubit], refreshed on every push notification.
final class const _NotificationsBell() extends StatelessWidget {

  /// Read there, so the count is fetched again on coming back, along with the orders,
  /// since the rider may have changed one opened from a notification.
  Future<void> _openNotifications(BuildContext context) async{
    final UnreadNotificationsCountCubit unreadCountCubit = context.read<UnreadNotificationsCountCubit>();
    final OrdersCubit ordersCubit = context.read<OrdersCubit>();
    final OrdersStatisticsCubit statisticsCubit = context.read<OrdersStatisticsCubit>();
    await Navigator.pushNamed<void>(context, Routes.notifications);
    // Closed when the session expired meanwhile, which removes the main page.
    if(unreadCountCubit.isClosed) return;
    unreadCountCubit.refresh();
    ordersCubit.refresh();
    statisticsCubit.init();
  }

  @override
  Semantics build(BuildContext context)
  => Semantics(
    label: context.l10n.notifications,
    button: true,
    child: GestureDetector(
      onTap: () => _openNotifications(context),
      child: BlocBuilder<UnreadNotificationsCountCubit, int>(
        builder: (BuildContext context, int count)
        => Badge.count(
          count: count,
          isLabelVisible: count > 0,
          offset: const Offset(-2.0, -2.0),
          child: const CircleAvatar(
            radius: 24.0,
            backgroundColor: Colors.white,
            child: Icon(Icons.notifications_none_rounded, size: 26.0, color: Colors.black87)
          )
        )
      )
    )
  );
}
