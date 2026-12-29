import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/trip_bloc.dart';
import 'trip_action_button.dart';
import 'trip_header.dart';
import 'trip_metrics.dart';
import 'trip_points_card.dart';

class TripPanel extends StatelessWidget {
  const TripPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 16,
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: BlocBuilder<TripBloc, TripState>(
            builder: (_, state) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                TripHeader(state: state),
                if (state.route case final route?)
                  TripMetrics(
                    route: route,
                    travelled: state.travelled,
                    isLive: state.isConnected,
                    showProgress: state.isCaptainVisible,
                  ),
                TripPointsCard(state: state),
                TripActionButton(status: state.status),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
