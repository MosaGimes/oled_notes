import 'dart:async';
import 'package:flutter/foundation.dart';

/// Lightweight debouncer used for real-time note autosave and instant search.
class Debouncer {
  Debouncer({required this.duration});

  Duration duration;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }

  void flush(VoidCallback action) {
    if (_timer?.isActive ?? false) {
      _timer?.cancel();
      action();
    }
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() => cancel();
}
