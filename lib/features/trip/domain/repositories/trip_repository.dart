import 'package:latlong2/latlong.dart';

import '../entities/place.dart';
import '../entities/trip_route.dart';

abstract interface class TripRepository {
  Future<Place> getPlace(LatLng location);

  Future<TripRoute> getRoute({required LatLng from, required LatLng to});
}
