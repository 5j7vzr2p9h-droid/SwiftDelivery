import 'package:flutter/material.dart';

import '../constants/numerical_values.dart';

/// The white bordered box the pages' sections are shown in.
final class const AppCard({
  super.key,
  required final Widget _child,
  final EdgeInsetsGeometry _padding = const EdgeInsets.all(defaultItemsSeparator),
  final VoidCallback? _onTap
}) extends StatelessWidget {

  @override
  Material build(BuildContext context)
  => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.all(Radius.circular(defaultRadius)),
      side: BorderSide(color: Theme.of(context).colorScheme.outline)
    ),
    clipBehavior: .antiAlias,
    child: InkWell(
      onTap: _onTap,
      child: Padding(padding: _padding, child: _child)
    )
  );
}
