import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/constants/map_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/trip_route.dart';
import '../bloc/trip_bloc.dart';
import 'lat_lng_mapper.dart';
import 'map_icons.dart';

class TripMap extends StatefulWidget {
  const TripMap({super.key, required this.padding});

  final EdgeInsets padding;

  @override
  State<TripMap> createState() => _TripMapState();
}

class _TripMapState extends State<TripMap> with SingleTickerProviderStateMixin {
  static const _trackingZoom = 15.0;
  static const _routePadding = 56.0;

  late final _movement = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..addListener(_followCaptain);
  final _travelled = Tween<double>(begin: 0, end: 0);

  GoogleMapController? _controller;
  MapIcons? _icons;
  TripRoute? _route;
  TripStatus _status = TripStatus.selecting;
  Set<Polyline> _polylines = const {};
  bool _isFollowing = false;

  double get _currentDistance => _travelled.evaluate(_movement);

  LatLng get _captainPosition =>
      _route!.geometry.positionAt(_currentDistance).toGoogle();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_icons == null) _loadIcons();
  }

  @override
  void didUpdateWidget(TripMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.padding != widget.padding &&
        _status == TripStatus.routeReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showRoute());
    }
  }

  @override
  void dispose() {
    _movement.dispose();
    super.dispose();
  }

  Future<void> _loadIcons() async {
    final icons = await MapIcons.load(MediaQuery.devicePixelRatioOf(context));
    if (mounted) setState(() => _icons = icons);
  }

  void _onStateChanged(BuildContext context, TripState state) {
    final hasStarted =
        state.status == TripStatus.tracking && _status != TripStatus.tracking;
    _status = state.status;

    if (!identical(state.route, _route)) _replaceRoute(state.route);
    if (state.travelled != _travelled.end) _moveCaptain(state.travelled);
    if (hasStarted) _startFollowing();
  }

  void _replaceRoute(TripRoute? route) {
    _isFollowing = false;
    _movement.reset();
    _travelled
      ..begin = 0
      ..end = 0;
    setState(() {
      _route = route;
      _polylines = route == null ? const {} : _buildPolylines(route);
    });
    _showRoute();
  }

  void _moveCaptain(double travelled) {
    _travelled
      ..begin = _currentDistance
      ..end = travelled;
    _movement.forward(from: 0);
  }

  void _startFollowing() {
    setState(() => _isFollowing = true);
    _controller?.animateCamera(
      CameraUpdate.newLatLngZoom(_captainPosition, _trackingZoom),
      duration: const Duration(milliseconds: 800),
    );
  }

  void _followCaptain() {
    if (_isFollowing) {
      _controller?.moveCamera(CameraUpdate.newLatLng(_captainPosition));
    }
  }

  void _stopFollowing() {
    if (_isFollowing) setState(() => _isFollowing = false);
  }

  void _showRoute() {
    final route = _route;
    if (!mounted || route == null) return;
    _controller?.animateCamera(
      CameraUpdate.newLatLngBounds(
        route.points.toGoogleBounds(),
        _routePadding,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TripBloc, TripState>(
      listener: _onStateChanged,
      builder: (context, state) => Stack(
        children: [
          Listener(
            onPointerDown: (_) => _stopFollowing(),
            child: AnimatedBuilder(
              animation: _movement,
              builder: (_, _) => _buildMap(state),
            ),
          ),
          if (state.status == TripStatus.tracking && !_isFollowing)
            PositionedDirectional(
              end: 16,
              bottom: widget.padding.bottom + 16,
              child: FloatingActionButton.small(
                tooltip: 'تتبع السيارة',
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                onPressed: _startFollowing,
                child: const Icon(Icons.my_location),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMap(TripState state) {
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: MapConstants.riyadhCenter.toGoogle(),
        zoom: 12,
      ),
      cameraTargetBounds: CameraTargetBounds(
        LatLngBounds(
          southwest: MapConstants.riyadhSouthWest.toGoogle(),
          northeast: MapConstants.riyadhNorthEast.toGoogle(),
        ),
      ),
      minMaxZoomPreference: const MinMaxZoomPreference(9, 20),
      padding: widget.padding,
      compassEnabled: false,
      mapToolbarEnabled: false,
      myLocationButtonEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      zoomControlsEnabled: false,
      onMapCreated: (controller) => _controller = controller,
      onTap: (location) =>
          context.read<TripBloc>().add(MapTapped(location.toDomain())),
      polylines: _polylines,
      markers: _buildMarkers(state),
    );
  }

  Set<Polyline> _buildPolylines(TripRoute route) {
    final points = [for (final point in route.points) point.toGoogle()];

    Polyline line(String id, int width, int zIndex, Color color) => Polyline(
      polylineId: PolylineId(id),
      points: points,
      width: width,
      zIndex: zIndex,
      color: color,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      jointType: JointType.round,
    );

    return {
      line('outline', 9, 0, Colors.white),
      line('route', 5, 1, AppColors.primary),
    };
  }

  Set<Marker> _buildMarkers(TripState state) {
    final icons = _icons;
    if (icons == null) return const {};

    return {
      if (state.pickup case final pickup?)
        Marker(
          markerId: const MarkerId('pickup'),
          position: pickup.location.toGoogle(),
          icon: icons.pickup,
          anchor: const Offset(0.5, 0.5),
          consumeTapEvents: true,
        ),
      if (state.destination case final destination?)
        Marker(
          markerId: const MarkerId('destination'),
          position: destination.location.toGoogle(),
          icon: icons.destination,
          consumeTapEvents: true,
        ),
      if (_route case final route? when state.isCaptainVisible)
        Marker(
          markerId: const MarkerId('captain'),
          position: _captainPosition,
          rotation: route.geometry.bearingAt(_currentDistance),
          icon: icons.car,
          anchor: const Offset(0.5, 0.5),
          flat: true,
          alpha: state.isConnected ? 1 : 0.5,
          zIndexInt: 1,
          consumeTapEvents: true,
        ),
    };
  }
}
