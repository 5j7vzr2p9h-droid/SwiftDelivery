import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/extensions/amount_formatter.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';

final class const DeliveredSuccessDialog._(
  final String _orderNumber,
  {
    /// The cash the rider took, 0 when the order was paid already.
    required final double _collectedAmount
  }
) extends StatelessWidget {

  /// Completes with true when the rider chose to go back to the orders.
  static Future<bool> show(
    BuildContext context,
    {required String orderNumber, required double collectedAmount}
  )
  => showDialog<bool>(
    context: context,
    builder: (BuildContext _) => DeliveredSuccessDialog._(orderNumber, collectedAmount: collectedAmount)
  ).then<bool>((bool? isBackToOrders) => isBackToOrders ?? false);

  @override
  Dialog build(BuildContext context)
  => Dialog(
    insetPadding: const EdgeInsets.all(24.0),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 20.0),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: <Widget>[
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: IconButton(
              tooltip: context.l10n.close,
              onPressed: () => Navigator.pop(context, false),
              icon: const Icon(Icons.close_rounded)
            )
          ),
          const _CelebratedCheck(),
          const SizedBox(height: 12.0),
          Text(
            context.l10n.deliveredSuccessfully,
            textAlign: .center,
            style: TextStyles.font22Weight700
          ),
          const SizedBox(height: 4.0),
          Text(
            context.l10n.orderStatusUpdated,
            textAlign: .center,
            style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
          ),
          const SizedBox(height: 4.0),
          Text(
            "#$_orderNumber",
            textAlign: .center,
            style: TextStyles.font18Weight700
          ),
          if(_collectedAmount > 0) ...<Widget>[
            const SizedBox(height: 8.0),
            Text(
              context.l10n.collectedAmount(context.l10n.amountWithCurrency(_collectedAmount.formatted)),
              textAlign: .center,
              style: TextStyles.font16Weight700.copyWith(color: AppColors.of(context).success)
            )
          ],
          const SizedBox(height: 20.0),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.backToOrders)
          )
        ]
      )
    )
  );
}

/// A check in a circle, with sparks around it.
final class const _CelebratedCheck() extends StatelessWidget {
  static const double _size = 112.0;
  /// The sparks' directions, in degrees clockwise from the right, leaving the bottom empty.
  static const List<double> _sparksAngles = <double>[-160.0, -125.0, -55.0, -20.0, 20.0, 160.0];

  @override
  Center build(BuildContext context)
  => Center(
    child: SizedBox.square(
      dimension: _size,
      child: Stack(
        alignment: .center,
        children: <Widget>[
          for(final double angle in _sparksAngles)
            Align(
              alignment: Alignment(
                math.cos(angle * math.pi / 180.0),
                math.sin(angle * math.pi / 180.0)
              ),
              child: Transform.rotate(
                angle: angle * math.pi / 180.0,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: const StadiumBorder()
                  ),
                  child: const SizedBox(width: 14.0, height: 5.0)
                )
              )
            ),
          CircleAvatar(
            radius: 36.0,
            backgroundColor: AppColors.of(context).success,
            child: const Icon(Icons.check_rounded, size: 48.0, color: Colors.white)
          )
        ]
      )
    )
  );
}
