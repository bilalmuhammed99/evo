import 'package:latlong2/latlong.dart';

abstract final class MapConstants {
  static const tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const userAgent = 'riyadh_tracking_demo';

  static const riyadhCenter = LatLng(24.7136, 46.6753);
  static const riyadhSouthWest = LatLng(24.30, 46.30);
  static const riyadhNorthEast = LatLng(25.15, 47.15);

  static bool isInsideRiyadh(LatLng point) =>
      point.latitude >= riyadhSouthWest.latitude &&
      point.latitude <= riyadhNorthEast.latitude &&
      point.longitude >= riyadhSouthWest.longitude &&
      point.longitude <= riyadhNorthEast.longitude;
}
