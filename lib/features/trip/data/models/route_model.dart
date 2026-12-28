import 'package:latlong2/latlong.dart';

import '../../domain/entities/trip_route.dart';

class RouteModel {
  const RouteModel({required this.points, required this.durationSeconds});

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    final route = (json['routes'] as List).first as Map<String, dynamic>;
    final coordinates = (route['geometry'] as Map)['coordinates'] as List;

    return RouteModel(
      points: [
        for (final [num longitude, num latitude] in coordinates.cast<List>())
          LatLng(latitude.toDouble(), longitude.toDouble()),
      ],
      durationSeconds: (route['duration'] as num).toDouble(),
    );
  }

  final List<LatLng> points;
  final double durationSeconds;

  TripRoute toEntity() => TripRoute(
    points: points,
    duration: Duration(seconds: durationSeconds.round()),
  );
}
