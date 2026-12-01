import 'package:flutter/material.dart';

import '../../config/theming/app_colors.dart';
import '../utils/text_styles.dart';

final class const EmptyDataPlaceholder({
  super.key,
  required final IconData _iconData,
  required final String _title,
  final String? _description
}) extends StatelessWidget {

  @override
  Column build(BuildContext context)
  => Column(
    mainAxisSize: .min,
    spacing: 12.0,
    children: <Widget>[
      CircleAvatar(
        backgroundColor: AppColors.of(context).highlightContainer,
        radius: 48.0,
        child: Icon(
          _iconData,
          size: 44.0,
          color: AppColors.of(context).onHighlightContainer
        )
      ),
      Text(_title, style: TextStyles.font20Weight700, textAlign: .center),
      if(_description case final String description)
        Text(
          description,
          textAlign: .center,
          style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
        )
    ]
  );
}
