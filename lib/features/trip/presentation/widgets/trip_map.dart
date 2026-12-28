import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../../../core/constants/map_constants.dart';
import '../../domain/entities/trip_route.dart';
import '../bloc/trip_bloc.dart';
import 'captain_marker.dart';

class TripMap extends StatefulWidget {
  const TripMap({super.key});

  @override
  State<TripMap> createState() => _TripMapState();
}

class _TripMapState extends State<TripMap> {
  final _controller = MapController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _fitRoute(TripRoute route) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.fitCamera(
        CameraFit.coordinates(
          coordinates: route.points,
          padding: const EdgeInsets.fromLTRB(48, 96, 48, 48),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TripBloc, TripState>(
      listenWhen: (previous, current) =>
          current.route != null && previous.route != current.route,
      listener: (_, state) => _fitRoute(state.route!),
      child: FlutterMap(
        mapController: _controller,
        options: MapOptions(
          initialCenter: MapConstants.riyadhCenter,
          initialZoom: 13,
          minZoom: 9,
          maxZoom: 19,
          cameraConstraint: CameraConstraint.containCenter(
            bounds: LatLngBounds(
              MapConstants.riyadhSouthWest,
              MapConstants.riyadhNorthEast,
            ),
          ),
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
          onTap: (_, location) =>
              context.read<TripBloc>().add(MapTapped(location)),
        ),
        children: [
          TileLayer(
            urlTemplate: MapConstants.tileUrl,
            userAgentPackageName: MapConstants.userAgent,
          ),
          const _RouteLayer(),
          const _PointsLayer(),
          const _CaptainLayer(),
          SimpleAttributionLayer.singleLink(
            text: '© OpenStreetMap contributors',
          ),
        ],
      ),
    );
  }
}

class _RouteLayer extends StatelessWidget {
  const _RouteLayer();

  @override
  Widget build(BuildContext context) {
    final route = context.select((TripBloc bloc) => bloc.state.route);
    if (route == null) return const SizedBox.shrink();

    return PolylineLayer(
      polylines: [
        Polyline(
          points: route.points,
          strokeWidth: 6,
          color: Theme.of(context).colorScheme.primary,
          borderStrokeWidth: 2,
          borderColor: Colors.white,
        ),
      ],
    );
  }
}

class _PointsLayer extends StatelessWidget {
  const _PointsLayer();

  @override
  Widget build(BuildContext context) {
    final (pickup, destination) = context.select(
      (TripBloc bloc) =>
          (bloc.state.pickup?.location, bloc.state.destination?.location),
    );

    return MarkerLayer(
      markers: [
        if (pickup != null)
          Marker(
            point: pickup,
            child: const Icon(Icons.trip_origin, color: Colors.green, size: 28),
          ),
        if (destination != null)
          Marker(
            point: destination,
            width: 44,
            height: 44,
            alignment: Alignment.topCenter,
            child: const Icon(Icons.location_on, color: Colors.red, size: 44),
          ),
      ],
    );
  }
}

class _CaptainLayer extends StatelessWidget {
  const _CaptainLayer();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripBloc, TripState>(
      builder: (_, state) {
        final route = state.route;
        if (route == null || !state.isCaptainVisible) {
          return const SizedBox.shrink();
        }
        return CaptainMarker(
          geometry: route.geometry,
          travelled: state.travelled,
          isConnected: state.isConnected,
        );
      },
    );
  }
}
