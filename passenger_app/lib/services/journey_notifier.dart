import 'dart:ui';

class JourneyNotifier {
  static final List<VoidCallback> _listeners = [];

  static void addListener(VoidCallback callback) {
    _listeners.add(callback);
  }

  static void removeListener(VoidCallback callback) {
    _listeners.remove(callback);
  }

  static void notifyReset() {
    for (var listener in _listeners) {
      listener();
    }
  }
}
