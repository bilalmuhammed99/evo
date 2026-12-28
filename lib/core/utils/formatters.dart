import 'package:latlong2/latlong.dart';

String formatDistance(double meters) => meters < 1000
    ? '${meters.round()} م'
    : '${(meters / 1000).toStringAsFixed(1)} كم';

String formatDuration(Duration duration) {
  if (duration == Duration.zero) return '0 د';
  if (duration.inMinutes < 1) return 'أقل من دقيقة';
  if (duration.inHours < 1) return '${duration.inMinutes} د';
  return '${duration.inHours} س ${duration.inMinutes.remainder(60)} د';
}

String formatCoordinates(LatLng point) =>
    '${point.latitude.toStringAsFixed(5)}، ${point.longitude.toStringAsFixed(5)}';
