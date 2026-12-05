import 'dart:async';

import 'package:flutter/material.dart';

class AppTime {
  static final ValueNotifier<DateTime> _time = ValueNotifier(DateTime.now());
  static Timer? _timer;

  static ValueNotifier<DateTime> get listenable => _time;

  static void start() {
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      _time.value = DateTime.now();
    });
  }

  static void dispose() {
    _timer?.cancel();
  }
}
