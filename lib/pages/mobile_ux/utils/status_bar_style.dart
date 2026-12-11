import 'package:flutter/foundation.dart';

/// Whether the simulated status bar draws dark icons and text (for light app
/// screens) instead of white ones.
final ValueNotifier<bool> darkStatusIcons = ValueNotifier(false);

final List<(Object, bool)> _claims = [];

/// A screen asks for dark or light status icons while it is alive. The most
/// recent claim wins, and releasing one restores the previous claim, so
/// screens that are created and disposed out of order cannot clobber each other.
void claimStatusIcons(Object owner, {required bool dark}) {
  _claims.removeWhere((c) => identical(c.$1, owner));
  _claims.add((owner, dark));
  _publish();
}

void releaseStatusIcons(Object owner) {
  _claims.removeWhere((c) => identical(c.$1, owner));
  _publish();
}

void _publish() {
  // Deferred: callers run during initState / dispose while the tree is locked.
  Future.microtask(() => darkStatusIcons.value = _claims.isNotEmpty && _claims.last.$2);
}
