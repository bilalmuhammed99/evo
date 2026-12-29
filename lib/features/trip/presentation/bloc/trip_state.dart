part of 'trip_bloc.dart';

enum TripPoint { pickup, destination }

enum TripStatus {
  selecting,
  loadingRoute,
  routeReady,
  routeFailed,
  tracking,
  arrived,
}

enum TripNotice { outsideRiyadh, pointsTooClose, connectionRestored }

class TripState extends Equatable {
  const TripState({
    this.status = TripStatus.selecting,
    this.pickup,
    this.destination,
    this.activePoint,
    this.route,
    this.travelled = 0,
    this.isConnected = true,
    this.failure,
    this.notice,
  });

  const TripState.initial({bool isConnected = true})
    : this(activePoint: TripPoint.pickup, isConnected: isConnected);

  final TripStatus status;
  final Place? pickup;
  final Place? destination;
  final TripPoint? activePoint;
  final TripRoute? route;
  final double travelled;
  final bool isConnected;
  final Failure? failure;
  final TripNotice? notice;

  bool get canEditPoints =>
      status != TripStatus.tracking && status != TripStatus.arrived;

  bool get isCaptainVisible => !canEditPoints;

  Place? placeOf(TripPoint point) => switch (point) {
    TripPoint.pickup => pickup,
    TripPoint.destination => destination,
  };

  TripState withPlace(TripPoint point, Place place) => switch (point) {
    TripPoint.pickup => copyWith(pickup: place),
    TripPoint.destination => copyWith(destination: place),
  };

  TripState copyWith({
    TripStatus? status,
    Place? pickup,
    Place? destination,
    TripPoint? activePoint,
    TripRoute? route,
    double? travelled,
    bool? isConnected,
    Failure? failure,
    TripNotice? notice,
  }) => TripState(
    status: status ?? this.status,
    pickup: pickup ?? this.pickup,
    destination: destination ?? this.destination,
    activePoint: activePoint ?? this.activePoint,
    route: route ?? this.route,
    travelled: travelled ?? this.travelled,
    isConnected: isConnected ?? this.isConnected,
    failure: failure ?? this.failure,
    notice: notice,
  );

  @override
  List<Object?> get props => [
    status,
    pickup,
    destination,
    activePoint,
    route,
    travelled,
    isConnected,
    failure,
    notice,
  ];
}
