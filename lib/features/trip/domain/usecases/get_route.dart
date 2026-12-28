import 'package:latlong2/latlong.dart';

import '../entities/trip_route.dart';
import '../repositories/trip_repository.dart';

class GetRoute {
  const GetRoute(this._repository);

  final TripRepository _repository;

  Future<TripRoute> call({required LatLng from, required LatLng to}) =>
      _repository.getRoute(from: from, to: to);
}
