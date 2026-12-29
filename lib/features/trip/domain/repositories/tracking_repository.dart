import '../entities/trip_route.dart';

abstract interface class TrackingRepository {
  Stream<double> track(TripRoute route);

  void setConnected(bool isConnected);
}
