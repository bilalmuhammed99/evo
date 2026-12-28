import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riyadh_tracking/core/error/failures.dart';
import 'package:riyadh_tracking/features/trip/domain/entities/place.dart';
import 'package:riyadh_tracking/features/trip/domain/entities/tracking_event.dart';
import 'package:riyadh_tracking/features/trip/domain/entities/trip_route.dart';
import 'package:riyadh_tracking/features/trip/domain/repositories/tracking_repository.dart';
import 'package:riyadh_tracking/features/trip/domain/repositories/trip_repository.dart';
import 'package:riyadh_tracking/features/trip/domain/usecases/get_place.dart';
import 'package:riyadh_tracking/features/trip/domain/usecases/get_route.dart';
import 'package:riyadh_tracking/features/trip/domain/usecases/set_connection.dart';
import 'package:riyadh_tracking/features/trip/domain/usecases/track_captain.dart';
import 'package:riyadh_tracking/features/trip/presentation/bloc/trip_bloc.dart';

class MockTripRepository extends Mock implements TripRepository {}

class MockTrackingRepository extends Mock implements TrackingRepository {}

void main() {
  const pickup = LatLng(24.70, 46.60);
  const destination = LatLng(24.71, 46.60);
  const otherDestination = LatLng(24.72, 46.60);
  final route = TripRoute(
    points: const [pickup, destination],
    duration: const Duration(minutes: 5),
  );
  final otherRoute = TripRoute(
    points: const [pickup, otherDestination],
    duration: const Duration(minutes: 9),
  );

  late MockTripRepository trips;
  late MockTrackingRepository tracking;
  late StreamController<TrackingEvent> captain;
  late TripBloc bloc;

  setUpAll(() {
    registerFallbackValue(pickup);
    registerFallbackValue(route);
  });

  setUp(() {
    trips = MockTripRepository();
    tracking = MockTrackingRepository();
    captain = StreamController();
    when(() => trips.getPlace(any())).thenAnswer(
      (call) async => Place(
        location: call.positionalArguments.first as LatLng,
        name: 'طريق الملك فهد',
      ),
    );
    when(
      () => trips.getRoute(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => route);
    when(() => tracking.track(any())).thenAnswer((_) => captain.stream);
    bloc = TripBloc(
      getPlace: GetPlace(trips),
      getRoute: GetRoute(trips),
      trackCaptain: TrackCaptain(tracking),
      setConnection: SetConnection(tracking),
    );
  });

  tearDown(() => bloc.close());

  Future<void> send(TripEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> selectBoth() async {
    await send(const MapTapped(pickup));
    await send(const MapTapped(destination));
  }

  Future<void> startTrip() async {
    await selectBoth();
    await send(const TrackingStarted());
  }

  Future<void> receive(TrackingEvent event) async {
    captain.add(event);
    await pumpEventQueue();
  }

  test('selects both points with names and loads the route', () async {
    await selectBoth();
    expect(bloc.state.pickup?.name, 'طريق الملك فهد');
    expect(bloc.state.destination?.location, destination);
    expect(bloc.state.status, TripStatus.routeReady);
    expect(bloc.state.route, route);
    expect(bloc.state.activePoint, isNull);
  });

  test('keeps the point when its name cannot be loaded', () async {
    when(() => trips.getPlace(any())).thenThrow(const NetworkFailure());
    await send(const MapTapped(pickup));
    expect(bloc.state.pickup, const Place(location: pickup));
  });

  test('rejects points outside Riyadh every time', () async {
    final notices = <TripNotice?>[];
    final subscription = bloc.stream.listen((s) => notices.add(s.notice));
    await send(const MapTapped(LatLng(21.4, 39.8)));
    await send(const MapTapped(LatLng(21.4, 39.8)));
    expect(notices.nonNulls, hasLength(2));
    expect(bloc.state, const TripState.initial());
    await subscription.cancel();
  });

  test('rejects identical points', () async {
    await send(const MapTapped(pickup));
    await send(const MapTapped(pickup));
    expect(bloc.state.destination, isNull);
    expect(bloc.state.activePoint, TripPoint.destination);
  });

  test('reports a route failure and recovers on retry', () async {
    when(() => trips.getRoute(from: pickup, to: destination))
        .thenThrow(const NetworkFailure());
    await selectBoth();
    expect(bloc.state.status, TripStatus.routeFailed);
    expect(bloc.state.failure, isA<NetworkFailure>());

    when(() => trips.getRoute(from: pickup, to: destination))
        .thenAnswer((_) async => route);
    await send(const RouteRequested());
    expect(bloc.state.status, TripStatus.routeReady);
  });

  test('ignores an outdated route response', () async {
    final slow = Completer<TripRoute>();
    when(() => trips.getRoute(from: pickup, to: destination))
        .thenAnswer((_) => slow.future);
    when(() => trips.getRoute(from: pickup, to: otherDestination))
        .thenAnswer((_) async => otherRoute);

    await selectBoth();
    await send(const PointEditRequested(TripPoint.destination));
    await send(const MapTapped(otherDestination));
    slow.complete(route);
    await pumpEventQueue();
    expect(bloc.state.route, otherRoute);
  });

  test('ignores a route response after reset', () async {
    final slow = Completer<TripRoute>();
    when(() => trips.getRoute(from: pickup, to: destination))
        .thenAnswer((_) => slow.future);
    await selectBoth();
    await send(const TripReset());
    slow.complete(route);
    await pumpEventQueue();
    expect(bloc.state, const TripState.initial());
  });

  test('tracks through connection loss, recovery and arrival', () async {
    await startTrip();
    await receive(const PositionUpdated(100));
    expect(bloc.state.travelled, 100);

    await send(const ConnectionToggled());
    verify(() => tracking.setConnected(false)).called(1);
    await receive(const ConnectionLost());
    expect(bloc.state.isConnected, isFalse);
    expect(bloc.state.travelled, 100);

    await send(const ConnectionToggled());
    verify(() => tracking.setConnected(true)).called(1);
    await receive(const ConnectionRestored());
    await receive(const PositionUpdated(400));
    expect(bloc.state.isConnected, isTrue);
    expect(bloc.state.travelled, 400);

    await receive(PositionUpdated(route.length));
    expect(bloc.state.status, TripStatus.arrived);
  });

  test('ignores map taps while tracking', () async {
    await startTrip();
    await send(const MapTapped(otherDestination));
    expect(bloc.state.destination?.location, destination);
  });

  test('reset stops tracking', () async {
    await startTrip();
    await send(const TripReset());
    expect(captain.hasListener, isFalse);
    expect(bloc.state, const TripState.initial());
  });
}
