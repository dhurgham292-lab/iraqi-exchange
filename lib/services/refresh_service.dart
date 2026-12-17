
import 'dart:async';

class RefreshService {
  Timer? _timer;

  void start({
    required Future<void> Function() onRefresh,
    Duration interval = const Duration(minutes: 60),
  }) {
    stop();

    _timer = Timer.periodic(interval, (_) {
      onRefresh();
    });
  }

  Future<void> refreshNow(
    Future<void> Function() onRefresh,
  ) async {
    await onRefresh();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    stop();
  }
}
