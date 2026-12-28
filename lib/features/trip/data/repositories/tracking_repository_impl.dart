import '../../domain/entities/tracking_event.dart';
import '../../domain/entities/trip_route.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasources/captain_simulator.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  const TrackingRepositoryImpl(this._simulator);

  final CaptainSimulator _simulator;

  @override
  Stream<TrackingEvent> track(TripRoute route) => _simulator.start(route);

  @override
  void setConnected(bool isConnected) => _simulator.setConnected(isConnected);
}
