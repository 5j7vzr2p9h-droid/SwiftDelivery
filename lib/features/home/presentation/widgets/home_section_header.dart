import 'package:flutter/material.dart';

import '../../../../core/utils/text_styles.dart';

final class const HomeSectionHeader(
  final String _title,
  {
    super.key,
    /// At the other end of the row, e.g. a "view all" button.
    final Widget? _trailing
  }
) extends StatelessWidget {

  @override
  SizedBox build(BuildContext context)
  => SizedBox(
    // The same with or without a button, so the sections line up.
    height: 40.0,
    child: Row(
      children: <Widget>[
        Expanded(child: Text(_title, style: TextStyles.font18Weight700)),
        ?_trailing
      ]
    )
  );
}
