import '../entities/trip_route.dart';
import '../repositories/tracking_repository.dart';

class TrackCaptain {
  const TrackCaptain(this._repository);

  final TrackingRepository _repository;

  Stream<double> call(TripRoute route) => _repository.track(route);
}
