part of 'trip_bloc.dart';

sealed class TripEvent {
  const TripEvent();
}

final class MapTapped extends TripEvent {
  const MapTapped(this.location);

  final LatLng location;
}

final class PointEditRequested extends TripEvent {
  const PointEditRequested(this.point);

  final TripPoint point;
}

final class RouteRequested extends TripEvent {
  const RouteRequested();
}

final class TrackingStarted extends TripEvent {
  const TrackingStarted();
}

final class ConnectionToggled extends TripEvent {
  const ConnectionToggled();
}

final class TripReset extends TripEvent {
  const TripReset();
}

final class _PlaceRequested extends TripEvent {
  const _PlaceRequested(this.point, this.location);

  final TripPoint point;
  final LatLng location;
}

final class _TrackingReceived extends TripEvent {
  const _TrackingReceived(this.event);

  final TrackingEvent event;
}
