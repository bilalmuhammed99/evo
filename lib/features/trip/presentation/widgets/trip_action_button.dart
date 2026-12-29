import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/trip_bloc.dart';

class TripActionButton extends StatelessWidget {
  const TripActionButton({super.key, required this.status});

  final TripStatus status;

  @override
  Widget build(BuildContext context) => switch (status) {
    TripStatus.selecting || TripStatus.tracking => const SizedBox.shrink(),
    TripStatus.loadingRoute => const FilledButton(
      onPressed: null,
      child: SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
    ),
    TripStatus.routeReady => _button(
      context,
      'بدء الرحلة',
      const TrackingStarted(),
    ),
    TripStatus.routeFailed => _button(
      context,
      'إعادة المحاولة',
      const RouteRequested(),
    ),
    TripStatus.arrived => _button(context, 'رحلة جديدة', const TripReset()),
  };

  Widget _button(BuildContext context, String label, TripEvent event) =>
      FilledButton(
        onPressed: () => context.read<TripBloc>().add(event),
        child: Text(label),
      );
}
