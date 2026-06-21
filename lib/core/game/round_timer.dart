import 'dart:async';

typedef PeriodicTimerFactory =
    Timer Function(Duration duration, void Function(Timer timer) callback);

class RoundTimer {
  RoundTimer({PeriodicTimerFactory? periodicTimerFactory})
    : _periodicTimerFactory = periodicTimerFactory ?? Timer.periodic;

  final PeriodicTimerFactory _periodicTimerFactory;
  Timer? _timer;
  void Function()? _onTimeout;
  void Function(int remainingSeconds)? _onTick;
  int _remainingSeconds = 0;

  bool get isRunning => _timer?.isActive ?? false;
  int get remainingSeconds => _remainingSeconds;

  void start({
    required int initialSeconds,
    required void Function(int remainingSeconds) onTick,
    required void Function() onTimeout,
  }) {
    stop();
    _remainingSeconds = initialSeconds;
    _onTick = onTick;
    _onTimeout = onTimeout;

    if (_remainingSeconds <= 0) {
      _onTick?.call(0);
      _onTimeout?.call();
      return;
    }

    _onTick?.call(_remainingSeconds);
    _timer = _periodicTimerFactory(const Duration(seconds: 1), (_) {
      _tick();
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    stop();
    _onTick = null;
    _onTimeout = null;
  }

  void tickForTest([int ticks = 1]) {
    for (var index = 0; index < ticks; index++) {
      if (!isRunning && _remainingSeconds > 0) {
        _tick();
        continue;
      }
      if (isRunning) {
        _tick();
      }
    }
  }

  void _tick() {
    if (_remainingSeconds <= 0) {
      stop();
      return;
    }

    _remainingSeconds -= 1;
    _onTick?.call(_remainingSeconds);

    if (_remainingSeconds <= 0) {
      stop();
      _onTimeout?.call();
    }
  }
}
