import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/map_constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/place.dart';
import '../../domain/entities/tracking_event.dart';
import '../../domain/entities/trip_route.dart';
import '../../domain/usecases/get_place.dart';
import '../../domain/usecases/get_route.dart';
import '../../domain/usecases/set_connection.dart';
import '../../domain/usecases/track_captain.dart';

part 'trip_event.dart';
part 'trip_state.dart';

class TripBloc extends Bloc<TripEvent, TripState> {
  TripBloc({
    required this._getPlace,
    required this._getRoute,
    required this._trackCaptain,
    required this._setConnection,
  }) : super(const TripState.initial()) {
    on<MapTapped>(_onMapTapped);
    on<PointEditRequested>(_onPointEditRequested);
    on<_PlaceRequested>(_onPlaceRequested);
    on<RouteRequested>(_onRouteRequested, transformer: restartable());
    on<TrackingStarted>(_onTrackingStarted);
    on<_TrackingReceived>(_onTrackingReceived);
    on<ConnectionToggled>(_onConnectionToggled);
    on<TripReset>(_onTripReset);
  }

  static const _minTripMeters = 50;

  final GetPlace _getPlace;
  final GetRoute _getRoute;
  final TrackCaptain _trackCaptain;
  final SetConnection _setConnection;
  StreamSubscription<TrackingEvent>? _trackingSubscription;

  void _onMapTapped(MapTapped event, Emitter<TripState> emit) {
    final point = state.activePoint;
    if (point == null || !state.canEditPoints) return;

    final location = event.location;
    if (!MapConstants.isInsideRiyadh(location)) {
      return _notify(TripNotice.outsideRiyadh, emit);
    }

    final place = Place(location: location);
    final isPickup = point == TripPoint.pickup;
    final pickup = isPickup ? place : state.pickup;
    final destination = isPickup ? state.destination : place;

    if (pickup != null && destination != null) {
      final meters = const Distance().distance(
        pickup.location,
        destination.location,
      );
      if (meters < _minTripMeters) {
        return _notify(TripNotice.pointsTooClose, emit);
      }
    }

    emit(
      TripState(
        pickup: pickup,
        destination: destination,
        activePoint: switch ((pickup, destination)) {
          (null, _) => TripPoint.pickup,
          (_, null) => TripPoint.destination,
          _ => null,
        },
      ),
    );
    add(_PlaceRequested(point, location));
    if (pickup != null && destination != null) add(const RouteRequested());
  }

  void _onPointEditRequested(
    PointEditRequested event,
    Emitter<TripState> emit,
  ) {
    if (state.canEditPoints) emit(state.copyWith(activePoint: event.point));
  }

  Future<void> _onPlaceRequested(
    _PlaceRequested event,
    Emitter<TripState> emit,
  ) async {
    try {
      final place = await _getPlace(event.location);
      if (state.placeOf(event.point)?.location == event.location) {
        emit(state.withPlace(event.point, place));
      }
    } on Failure {
      return;
    }
  }

  Future<void> _onRouteRequested(
    RouteRequested event,
    Emitter<TripState> emit,
  ) async {
    final from = state.pickup?.location;
    final to = state.destination?.location;
    if (from == null || to == null || !state.canEditPoints) return;

    bool isCurrent() =>
        state.pickup?.location == from && state.destination?.location == to;

    emit(state.copyWith(status: TripStatus.loadingRoute));
    try {
      final route = await _getRoute(from: from, to: to);
      if (!isCurrent()) return;
      emit(state.copyWith(status: TripStatus.routeReady, route: route));
    } on Failure catch (failure) {
      if (!isCurrent()) return;
      emit(state.copyWith(status: TripStatus.routeFailed, failure: failure));
    }
  }

  void _onTrackingStarted(TrackingStarted event, Emitter<TripState> emit) {
    final route = state.route;
    if (route == null || state.status != TripStatus.routeReady) return;

    emit(state.copyWith(status: TripStatus.tracking));
    _trackingSubscription = _trackCaptain(route)
        .listen((event) => add(_TrackingReceived(event)));
  }

  void _onTrackingReceived(_TrackingReceived event, Emitter<TripState> emit) {
    final route = state.route;
    if (route == null || state.status != TripStatus.tracking) return;

    emit(switch (event.event) {
      PositionUpdated(:final travelled) => state.copyWith(
        travelled: travelled,
        status: travelled >= route.length ? TripStatus.arrived : null,
      ),
      ConnectionLost() => state.copyWith(isConnected: false),
      ConnectionRestored() => state.copyWith(isConnected: true),
    });
  }

  void _onConnectionToggled(ConnectionToggled event, Emitter<TripState> emit) {
    if (state.status == TripStatus.tracking) {
      _setConnection(isConnected: !state.isConnected);
    }
  }

  Future<void> _onTripReset(TripReset event, Emitter<TripState> emit) async {
    emit(const TripState.initial());
    await _trackingSubscription?.cancel();
  }

  void _notify(TripNotice notice, Emitter<TripState> emit) {
    emit(state.copyWith(notice: notice));
    emit(state.copyWith());
  }

  @override
  Future<void> close() async {
    await _trackingSubscription?.cancel();
    return super.close();
  }
}
