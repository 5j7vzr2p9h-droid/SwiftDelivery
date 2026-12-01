import 'package:flutter/widgets.dart';

extension SafeBottomPadding on EdgeInsets{
  /// Adds what covers the bottom of the screen (e.g. the system navigation bar),
  /// so the last item of a scroll view can always be scrolled above it.
  EdgeInsets withSafeBottom(BuildContext context)
  => copyWith(bottom: bottom + MediaQuery.paddingOf(context).bottom);
}
