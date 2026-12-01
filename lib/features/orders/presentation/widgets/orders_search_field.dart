import 'package:flutter/material.dart';

import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';

final class const OrdersSearchField({
  super.key,
  required final TextEditingController _textController,
  required final ValueChanged<String> _onChanged,
  required final VoidCallback _onClosed
}) extends StatelessWidget {

  @override
  TextField build(BuildContext context)
  => TextField(
    controller: _textController,
    autofocus: true,
    textInputAction: .search,
    style: TextStyles.font14Weight400,
    onChanged: _onChanged,
    decoration: InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      hintText: context.l10n.searchOrdersHint,
      prefixIcon: const Icon(Icons.search_rounded),
      suffixIcon: IconButton(
        tooltip: context.l10n.close,
        onPressed: _onClosed,
        icon: const Icon(Icons.close_rounded)
      )
    )
  );
}
