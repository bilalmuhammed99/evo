import 'dart:async';
import 'dart:math';

import '../../domain/entities/trip_route.dart';

class CaptainSimulator {
  CaptainSimulator({this.speedFactor = 10});

  static const updateInterval = Duration(seconds: 1);

  final double speedFactor;

  StreamController<double>? _controller;
  Timer? _timer;
  double _length = 0;
  double _travelled = 0;
  bool _isConnected = true;

  Stream<double> start(TripRoute route) {
    _stop();
    _length = route.length;
    _travelled = 0;
    _isConnected = true;

    final metersPerSecond = _length / max(route.duration.inSeconds, 1);
    final step = metersPerSecond * speedFactor * updateInterval.inSeconds;
    final controller = StreamController<double>(onCancel: _stop);

    _controller = controller;
    _timer = Timer.periodic(updateInterval, (_) => _advance(step));
    return controller.stream;
  }

  void setConnected(bool isConnected) {
    if (isConnected == _isConnected) return;

    _isConnected = isConnected;
    if (isConnected) _report();
  }

  void _advance(double step) {
    _travelled = min(_travelled + step, _length);
    if (_travelled >= _length) _timer?.cancel();
    if (_isConnected) _report();
  }

  void _report() {
    _controller?.add(_travelled);
    if (_travelled >= _length) _stop();
  }

  void _stop() {
    _timer?.cancel();
    _controller?.close();
    _controller = null;
  }
}
