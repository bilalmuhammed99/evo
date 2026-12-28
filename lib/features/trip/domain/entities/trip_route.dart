import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import '../services/route_geometry.dart';

class TripRoute extends Equatable {
  TripRoute({required this.points, required this.duration})
    : geometry = RouteGeometry(points);

  final List<LatLng> points;
  final Duration duration;
  final RouteGeometry geometry;

  double get length => geometry.length;

  double remainingDistance(double travelled) =>
      (length - travelled).clamp(0, length).toDouble();

  Duration remainingDuration(double travelled) => length == 0
      ? Duration.zero
      : duration * (remainingDistance(travelled) / length);

  @override
  List<Object?> get props => [points, duration];
}
