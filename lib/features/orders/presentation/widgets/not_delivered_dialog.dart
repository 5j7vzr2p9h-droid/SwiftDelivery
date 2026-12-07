import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/failure_message.dart';
import '../../../../core/utils/app_icons.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../di.dart';
import '../../domain/entities/not_delivered_reason_entity.dart';
import '../viewmodels/not_delivered_reasons_viewmodel/not_delivered_reasons_cubit.dart';
import '../viewmodels/not_delivered_reasons_viewmodel/not_delivered_reasons_state.dart';
import '../viewmodels/order_delivery_viewmodel/order_delivery_cubit.dart';
import '../viewmodels/order_delivery_viewmodel/order_delivery_state.dart';

/// Asks why the order couldn't be delivered, then marks it as not delivered through the page's [OrderDeliveryCubit].
/// Closes itself once it's marked.
final class const NotDeliveredDialog._() extends StatefulWidget {

  static Future<void> show(BuildContext context){
    final OrderDeliveryCubit orderDeliveryCubit = context.read<OrderDeliveryCubit>();
    return showDialog<void>(
      context: context,
      builder: (BuildContext _) => MultiBlocProvider(
        providers: <BlocProvider>[
          BlocProvider<OrderDeliveryCubit>.value(value: orderDeliveryCubit),
          BlocProvider<NotDeliveredReasonsCubit>(
            create: (BuildContext _) => getIt<NotDeliveredReasonsCubit>()..init()
          )
        ],
        child: const NotDeliveredDialog._()
      )
    );
  }

  @override
  State<NotDeliveredDialog> createState() => _NotDeliveredDialogState();
}

final class _NotDeliveredDialogState extends State<NotDeliveredDialog> {
  final ValueNotifier<NotDeliveredReasonEntity?> _selectedReason = ValueNotifier<NotDeliveredReasonEntity?>(null);
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose(){
    _selectedReason.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  BlocConsumer<OrderDeliveryCubit, OrderDeliveryState> build(BuildContext context)
  => BlocConsumer<OrderDeliveryCubit, OrderDeliveryState>(
    listener: (BuildContext context, OrderDeliveryState state){
      if(state is MarkAsNotDeliveredSuccessState)
        Navigator.pop(context);
    },
    builder: (BuildContext context, OrderDeliveryState state)
    => PopScope<void>(
      // The request is already sent, the rider waits for its result.
      canPop: !state.isLoading,
      child: Dialog(
        insetPadding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 20.0),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .stretch,
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  tooltip: context.l10n.close,
                  onPressed: state.isLoading ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded)
                )
              ),
              const _NotDeliveredIcon(),
              const SizedBox(height: 12.0),
              Text(
                context.l10n.notDeliveredReasonTitle,
                textAlign: .center,
                style: TextStyles.font22Weight700
              ),
              const SizedBox(height: 20.0),
              _ReasonDropdown(_selectedReason, enabled: !state.isLoading),
              const SizedBox(height: 12.0),
              ValueListenableBuilder<NotDeliveredReasonEntity?>(
                valueListenable: _selectedReason,
                builder: (BuildContext context, NotDeliveredReasonEntity? reason, Widget? _)
                => TextField(
                  controller: _noteController,
                  enabled: !state.isLoading,
                  minLines: 3,
                  maxLines: 5,
                  style: TextStyles.font14Weight400,
                  decoration: InputDecoration(
                    hintText: reason?.isNoteRequired ?? false
                      ? context.l10n.notDeliveredRequiredNoteHint
                      : context.l10n.notDeliveredNoteHint,
                    prefixIcon: const Padding(
                      padding: EdgeInsetsDirectional.only(bottom: 48.0),
                      child: Icon(Icons.edit_outlined, size: 20.0)
                    )
                  )
                )
              ),
              if(state case MarkAsNotDeliveredFailureState(:final Failure failure)) Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Text(
                  failure.mapFailureToMessage(context),
                  textAlign: .center,
                  style: TextStyles.font12Weight700.copyWith(color: Theme.of(context).colorScheme.error)
                )
              ),
              const SizedBox(height: 20.0),
              ListenableBuilder(
                // The note is listened to as well, for the reasons that require one.
                listenable: Listenable.merge(<Listenable>[_selectedReason, _noteController]),
                builder: (BuildContext context, Widget? _)
                => ElevatedButton(
                  onPressed: switch(_selectedReason.value){
                    final NotDeliveredReasonEntity reason when !state.isLoading
                      && (!reason.isNoteRequired || _noteController.text.trim().isNotEmpty)
                      => () => context.read<OrderDeliveryCubit>().markAsNotDelivered(
                        reasonId: reason.id,
                        note: _noteController.text
                      ),
                    _ => null
                  },
                  child: state is MarkAsNotDeliveredLoadingState
                    ? const SizedBox.square(
                      dimension: 24.0,
                      child: CircularProgressIndicator(strokeWidth: 2.5)
                    )
                    : Text(context.l10n.confirm)
                )
              ),
              const SizedBox(height: 8.0),
              ElevatedButton(
                onPressed: state.isLoading ? null : () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.of(context).mutedContainer,
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                  textStyle: TextStyles.font16Weight700
                ),
                child: Text(context.l10n.cancel)
              )
            ]
          )
        )
      )
    )
  );
}

/// A box with a cross on it.
final class const _NotDeliveredIcon() extends StatelessWidget {

  @override
  Center build(BuildContext context){
    final Color error = Theme.of(context).colorScheme.error;
    return Center(
      child: SizedBox.square(
        dimension: 72.0,
        child: Stack(
          children: <Widget>[
            Icon(AppIcons.box, size: 64.0, color: error),
            PositionedDirectional(
              bottom: 0.0,
              end: 0.0,
              child: DecoratedBox(
                decoration: const ShapeDecoration(
                  color: Colors.white,
                  shape: CircleBorder()
                ),
                child: Icon(Icons.cancel_rounded, size: 30.0, color: error)
              )
            )
          ]
        )
      )
    );
  }
}

final class const _ReasonDropdown(
  final ValueNotifier<NotDeliveredReasonEntity?> _selectedReason,
  {required final bool _enabled}
) extends StatelessWidget {

  @override
  BlocBuilder<NotDeliveredReasonsCubit, NotDeliveredReasonsState> build(BuildContext context)
  => BlocBuilder<NotDeliveredReasonsCubit, NotDeliveredReasonsState>(
    builder: (BuildContext context, NotDeliveredReasonsState state)
    => switch(state){
      NotDeliveredReasonsGetFailureState(:final Failure failure) => Row(
        children: <Widget>[
          Expanded(
            child: Text(
              failure.mapFailureToMessage(context),
              style: TextStyles.font12Weight700.copyWith(color: Theme.of(context).colorScheme.error)
            )
          ),
          TextButton.icon(
            onPressed: context.read<NotDeliveredReasonsCubit>().init,
            iconAlignment: .end,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.retry)
          )
        ]
      ),
      _ => DropdownButtonFormField<NotDeliveredReasonEntity>(
        initialValue: _selectedReason.value,
        isExpanded: true,
        hint: Text(context.l10n.chooseReason, style: TextStyles.font14Weight400),
        icon: state is NotDeliveredReasonsGetSuccessState
          ? const Icon(Icons.keyboard_arrow_down_rounded)
          : const SizedBox.square(
            dimension: 18.0,
            child: CircularProgressIndicator(strokeWidth: 2.0)
          ),
        borderRadius: const BorderRadius.all(Radius.circular(14.0)),
        style: TextStyles.font14Weight400.copyWith(color: Theme.of(context).colorScheme.onSurface),
        onChanged: _enabled
          ? (NotDeliveredReasonEntity? reason) => _selectedReason.value = reason
          : null,
        items: <DropdownMenuItem<NotDeliveredReasonEntity>>[
          if(state case NotDeliveredReasonsGetSuccessState(:final List<NotDeliveredReasonEntity> reasons))
            for(final NotDeliveredReasonEntity reason in reasons)
              DropdownMenuItem<NotDeliveredReasonEntity>(value: reason, child: Text(reason.name))
        ]
      )
    }
  );
}
