import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:riyadh_tracking/features/trip/data/datasources/captain_simulator.dart';
import 'package:riyadh_tracking/features/trip/domain/entities/tracking_event.dart';
import 'package:riyadh_tracking/features/trip/domain/entities/trip_route.dart';

void main() {
  final route = TripRoute(
    points: const [LatLng(24.70, 46.60), LatLng(24.71, 46.60)],
    duration: const Duration(seconds: 100),
  );
  late CaptainSimulator simulator;
  late List<TrackingEvent> events;
  late bool isDone;

  setUp(() {
    simulator = CaptainSimulator();
    events = [];
    isDone = false;
  });

  void start() =>
      simulator.start(route).listen(events.add, onDone: () => isDone = true);

  double lastTravelled() => (events.last as PositionUpdated).travelled;

  test('advances until arrival then closes', () {
    fakeAsync((async) {
      start();
      async.elapse(const Duration(seconds: 3));
      expect(events, hasLength(3));
      expect(lastTravelled(), closeTo(route.length * 0.3, 0.01));

      async.elapse(const Duration(seconds: 20));
      expect(lastTravelled(), route.length);
      expect(isDone, isTrue);
      expect(async.periodicTimerCount, 0);
    });
  });

  test('is silent while offline and catches up when restored', () {
    fakeAsync((async) {
      start();
      async.elapse(const Duration(seconds: 1));
      simulator.setConnected(false);
      async.elapse(const Duration(seconds: 4));
      expect(events.last, const ConnectionLost());

      simulator.setConnected(true);
      async.flushMicrotasks();
      expect(events[events.length - 2], const ConnectionRestored());
      expect(lastTravelled(), closeTo(route.length * 0.5, 0.01));
    });
  });

  test('reports an offline arrival after recovery', () {
    fakeAsync((async) {
      start();
      simulator.setConnected(false);
      async.elapse(const Duration(seconds: 30));
      expect(isDone, isFalse);

      simulator.setConnected(true);
      async.flushMicrotasks();
      expect(lastTravelled(), route.length);
      expect(isDone, isTrue);
    });
  });

  test('stops when the listener cancels', () {
    fakeAsync((async) {
      final subscription = simulator.start(route).listen(events.add);
      subscription.cancel();
      async.elapse(const Duration(seconds: 5));
      expect(events, isEmpty);
      expect(async.periodicTimerCount, 0);
    });
  });
}
