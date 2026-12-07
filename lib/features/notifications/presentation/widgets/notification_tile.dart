import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/date_formatter.dart';
import '../../../../core/utils/app_icons.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/notification_entity.dart';

/// An unread one stands out with a bold title and a dot.
final class const NotificationTile(
  final NotificationEntity _notification,
  {
    super.key,
    required final VoidCallback _onTap
  }
) extends StatelessWidget {

  @override
  AppCard build(BuildContext context){
    final Color subtitleColor = AppColors.of(context).subtitle!;
    final bool isUnread = !_notification.isRead;
    return AppCard(
      onTap: _onTap,
      child: Row(
        crossAxisAlignment: .start,
        spacing: 12.0,
        children: <Widget>[
          CircleAvatar(
            radius: 20.0,
            backgroundColor: isUnread ? AppColors.of(context).highlightContainer : AppColors.of(context).mutedContainer,
            child: Icon(
              _notification.orderId == null ? Icons.notifications_none_rounded : AppIcons.box,
              size: 22.0,
              color: isUnread ? AppColors.of(context).onHighlightContainer : subtitleColor
            )
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              spacing: 2.0,
              children: <Widget>[
                if(_notification.title.isNotEmpty)
                  Text(
                    _notification.title,
                    style: isUnread ? TextStyles.font14Weight700 : TextStyles.font14Weight400
                  ),
                if(_notification.body.isNotEmpty)
                  Text(_notification.body, style: TextStyles.font12Weight400.copyWith(color: subtitleColor)),
                if(_notification.createdAt case final DateTime createdAt)
                  Text(
                    createdAt.formattedDayAndTime(context.l10n.localeName),
                    style: TextStyles.font12Weight400.copyWith(color: subtitleColor)
                  )
              ]
            )
          ),
          if(isUnread)
            Padding(
              padding: const EdgeInsets.only(top: 6.0),
              child: CircleAvatar(radius: 4.0, backgroundColor: Theme.of(context).colorScheme.primary)
            )
        ]
      )
    );
  }
}
