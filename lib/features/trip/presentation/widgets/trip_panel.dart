import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/trip_bloc.dart';
import 'point_field.dart';
import 'trip_actions.dart';
import 'trip_metrics.dart';

class TripPanel extends StatelessWidget {
  const TripPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: BlocBuilder<TripBloc, TripState>(
            builder: (_, state) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (final point in TripPoint.values)
                  PointField(
                    point: point,
                    place: state.placeOf(point),
                    isActive: state.canEditPoints && state.activePoint == point,
                    isEnabled: state.canEditPoints,
                  ),
                if (state.route case final route?)
                  TripMetrics(
                    distance: route.remainingDistance(state.travelled),
                    duration: route.remainingDuration(state.travelled),
                    isLive: state.isConnected,
                  ),
                TripActions(state: state),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
