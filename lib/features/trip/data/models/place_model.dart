import 'package:latlong2/latlong.dart';

import '../../domain/entities/place.dart';

class PlaceModel {
  const PlaceModel({this.name, this.road, this.suburb});

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    final address = json['address'] as Map<String, dynamic>? ?? const {};

    return PlaceModel(
      name: json['name'] as String?,
      road: address['road'] as String?,
      suburb: address['suburb'] as String?,
    );
  }

  final String? name;
  final String? road;
  final String? suburb;

  Place toEntity(LatLng location) {
    final parts = {
      name,
      road,
      suburb,
    }.nonNulls.where((part) => part.isNotEmpty).take(2);

    return Place(
      location: location,
      name: parts.isEmpty ? null : parts.join('، '),
    );
  }
}
