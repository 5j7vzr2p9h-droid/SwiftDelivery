import 'package:flutter/material.dart';

import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/widgets/empty_data_placeholder.dart';

/// Takes the place of the tabs that aren't built yet.
final class const ComingSoonTab(final String _title, {super.key}) extends StatelessWidget {

  @override
  Scaffold build(BuildContext context)
  => Scaffold(
    appBar: AppBar(title: Text(_title)),
    body: Center(
      child: EmptyDataPlaceholder(
        iconData: Icons.construction_rounded,
        title: context.l10n.comingSoon,
        description: context.l10n.comingSoonDescription
      )
    )
  );
}
