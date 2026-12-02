import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/enums/order_status.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';

final class const OrderStatusChip(final OrderStatus _status, {super.key}) extends StatelessWidget {

  ({Color background, Color foreground}) _colors(BuildContext context)
  => switch(_status){
    .assigned || .pickedUp || .onTheWay => (
      background: AppColors.of(context).highlightContainer!,
      foreground: AppColors.of(context).onHighlightContainer!
    ),
    .delivered => (
      background: AppColors.of(context).success!.withValues(alpha: 0.12),
      foreground: AppColors.of(context).success!
    ),
    .notDelivered => (
      background: Theme.of(context).colorScheme.errorContainer,
      foreground: Theme.of(context).colorScheme.error
    ),
    .cancelled => (
      background: AppColors.of(context).mutedContainer!,
      foreground: AppColors.of(context).subtitle!
    )
  };

  String _label(BuildContext context)
  => switch(_status){
    .assigned => context.l10n.assigned,
    .pickedUp => context.l10n.pickedUp,
    .onTheWay => context.l10n.onTheWay,
    .delivered => context.l10n.delivered,
    .notDelivered => context.l10n.notDelivered,
    .cancelled => context.l10n.cancelled
  };

  @override
  DecoratedBox build(BuildContext context){
    final ({Color background, Color foreground}) colors = _colors(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.background,
        shape: const StadiumBorder()
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
        child: Text(
          _label(context),
          style: TextStyles.font12Weight700.copyWith(color: colors.foreground)
        )
      )
    );
  }
}
