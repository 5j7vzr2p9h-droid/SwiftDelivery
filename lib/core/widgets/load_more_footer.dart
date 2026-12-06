import 'package:flutter/material.dart';

import '../errors/failures.dart';
import 'inline_failure.dart';

/// The end of a paginated list: a loader while the next page loads,
/// or why it failed with a retry button.
final class const LoadMoreFooter({
  super.key,
  required final Failure? _failure,
  required final VoidCallback _onRetry
}) extends StatelessWidget {

  @override
  Widget build(BuildContext context)
  => switch(_failure){
    null => const Center(child: CircularProgressIndicator()),
    final Failure failure => InlineFailure(failure: failure, onRetry: _onRetry)
  };
}
