import 'package:latlong2/latlong.dart';

import '../entities/place.dart';
import '../repositories/trip_repository.dart';

class GetPlace {
  const GetPlace(this._repository);

  final TripRepository _repository;

  Future<Place> call(LatLng location) => _repository.getPlace(location);
}
