import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:riyadh_tracking/features/trip/domain/services/route_geometry.dart';

void main() {
  const start = LatLng(24.70, 46.60);
  const corner = LatLng(24.71, 46.60);
  const end = LatLng(24.71, 46.61);
  final geometry = RouteGeometry(const [start, start, corner, corner, end]);
  final firstLeg = const Distance(roundResult: false).distance(start, corner);

  test('clamps positions to the route ends', () {
    expect(geometry.positionAt(-5), start);
    expect(geometry.positionAt(geometry.length + 5), end);
  });

  test('interpolates along a segment', () {
    final middle = geometry.positionAt(firstLeg / 2);
    expect(middle.latitude, closeTo(24.705, 1e-6));
    expect(middle.longitude, closeTo(46.60, 1e-6));
  });

  test('bearing follows the road', () {
    expect(geometry.bearingAt(0), closeTo(0, 0.5));
    expect(geometry.bearingAt(firstLeg / 2), closeTo(0, 0.5));
    expect(geometry.bearingAt(firstLeg), closeTo(45, 2));
    expect(geometry.bearingAt(geometry.length), closeTo(90, 0.5));
  });

  test('supports a single point', () {
    final single = RouteGeometry(const [start]);
    expect(single.length, 0);
    expect(single.positionAt(10), start);
  });
}
