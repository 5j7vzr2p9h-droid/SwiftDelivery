import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback;

final class Debouncer {
  final Duration _delay;
  Timer? _timer;

  Debouncer({required this._delay});

  void run(VoidCallback action){
    cancel();
    _timer = Timer(_delay, action);
  }

  void cancel() => _timer?.cancel();
}
