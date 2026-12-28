import '../entities/tracking_event.dart';
import '../entities/trip_route.dart';

abstract interface class TrackingRepository {
  Stream<TrackingEvent> track(TripRoute route);

  void setConnected(bool isConnected);
}
