import 'package:latlong2/latlong.dart';

import '../../domain/entities/place.dart';

class PlaceModel {
  const PlaceModel({this.road, this.district});

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    final components = [
      for (final result in json['results'] as List)
        ...(result['address_components'] as List).cast<Map<String, dynamic>>(),
    ];

    String? nameOf(String type) => components
        .where((component) => (component['types'] as List).contains(type))
        .map((component) => component['long_name'] as String)
        .firstOrNull;

    return PlaceModel(
      road: nameOf('route'),
      district: nameOf('sublocality') ?? nameOf('neighborhood'),
    );
  }

  final String? road;
  final String? district;

  Place toEntity(LatLng location) {
    final parts = [road, district].nonNulls;

    return Place(
      location: location,
      name: parts.isEmpty ? null : parts.join('، '),
    );
  }
}
