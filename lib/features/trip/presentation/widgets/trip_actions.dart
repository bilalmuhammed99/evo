import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../bloc/trip_bloc.dart';

class TripActions extends StatelessWidget {
  const TripActions({super.key, required this.state});

  final TripState state;

  @override
  Widget build(BuildContext context) {
    void send(TripEvent event) => context.read<TripBloc>().add(event);

    return switch (state.status) {
      TripStatus.selecting => const SizedBox.shrink(),
      TripStatus.loadingRoute => const Padding(
        padding: EdgeInsets.all(8),
        child: LinearProgressIndicator(),
      ),
      TripStatus.routeFailed => _ActionRow(
        message: _failureMessage,
        primaryLabel: 'إعادة المحاولة',
        onPrimary: () => send(const RouteRequested()),
        onReset: () => send(const TripReset()),
      ),
      TripStatus.routeReady => _ActionRow(
        primaryLabel: 'بدء الرحلة',
        onPrimary: () => send(const TrackingStarted()),
        onReset: () => send(const TripReset()),
      ),
      TripStatus.tracking => _ActionRow(
        primaryLabel: state.isConnected ? 'قطع الاتصال' : 'استعادة الاتصال',
        onPrimary: () => send(const ConnectionToggled()),
        onReset: () => send(const TripReset()),
      ),
      TripStatus.arrived => _ActionRow(
        message: 'وصل الكابتن إلى الوجهة',
        primaryLabel: 'رحلة جديدة',
        onPrimary: () => send(const TripReset()),
      ),
    };
  }

  String get _failureMessage => switch (state.failure) {
    NetworkFailure() => 'تعذر الاتصال بالإنترنت',
    NoRouteFailure() => 'لا يوجد طريق بين النقطتين',
    _ => 'تعذر تحميل المسار',
  };
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.primaryLabel,
    required this.onPrimary,
    this.onReset,
    this.message,
  });

  final String primaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback? onReset;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (message case final message?)
          Text(message, textAlign: TextAlign.center),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: FilledButton(
                onPressed: onPrimary,
                child: Text(primaryLabel),
              ),
            ),
            if (onReset != null)
              OutlinedButton(onPressed: onReset, child: const Text('إلغاء')),
          ],
        ),
      ],
    );
  }
}
