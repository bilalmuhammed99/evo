import 'dart:math';

import 'package:google_maps_flutter/google_maps_flutter.dart' as google;
import 'package:latlong2/latlong.dart';

extension LatLngToGoogle on LatLng {
  google.LatLng toGoogle() => google.LatLng(latitude, longitude);
}

extension GoogleToLatLng on google.LatLng {
  LatLng toDomain() => LatLng(latitude, longitude);
}

extension LatLngListToGoogle on List<LatLng> {
  google.LatLngBounds toGoogleBounds() {
    final latitudes = map((point) => point.latitude);
    final longitudes = map((point) => point.longitude);

    return google.LatLngBounds(
      southwest: google.LatLng(latitudes.reduce(min), longitudes.reduce(min)),
      northeast: google.LatLng(latitudes.reduce(max), longitudes.reduce(max)),
    );
  }
}
