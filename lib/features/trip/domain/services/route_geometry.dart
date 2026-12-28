import 'package:latlong2/latlong.dart';

class RouteGeometry {
  RouteGeometry(this.points)
    : assert(points.isNotEmpty),
      _distances = _accumulate(points);

  static const _calculator = Distance(roundResult: false);
  static const _bearingWindow = 12.0;

  final List<LatLng> points;
  final List<double> _distances;

  double get length => _distances.last;

  LatLng positionAt(double travelled) {
    if (travelled <= 0) return points.first;
    if (travelled >= length) return points.last;

    final end = _distances.indexWhere((distance) => distance >= travelled);
    final start = end - 1;
    final fraction =
        (travelled - _distances[start]) / (_distances[end] - _distances[start]);
    final from = points[start];
    final to = points[end];

    return LatLng(
      from.latitude + (to.latitude - from.latitude) * fraction,
      from.longitude + (to.longitude - from.longitude) * fraction,
    );
  }

  double bearingAt(double travelled) {
    final position = travelled.clamp(0, length).toDouble();
    return _calculator.bearing(
      positionAt(position - _bearingWindow),
      positionAt(position + _bearingWindow),
    );
  }

  static List<double> _accumulate(List<LatLng> points) {
    final distances = [0.0];
    for (var i = 1; i < points.length; i++) {
      distances.add(
        distances.last + _calculator.distance(points[i - 1], points[i]),
      );
    }
    return distances;
  }
}
