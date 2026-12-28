import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';

class TripMetrics extends StatelessWidget {
  const TripMetrics({
    super.key,
    required this.distance,
    required this.duration,
    required this.isLive,
  });

  final double distance;
  final Duration duration;
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    final suffix = isLive ? '' : ' (آخر تحديث)';

    return Opacity(
      opacity: isLive ? 1 : 0.6,
      child: Row(
        children: [
          Expanded(
            child: _Metric(
              label: 'المسافة المتبقية$suffix',
              value: formatDistance(distance),
            ),
          ),
          Expanded(
            child: _Metric(
              label: 'الوصول خلال$suffix',
              value: formatDuration(duration),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(label, style: texts.bodySmall),
        Text(value, style: texts.titleLarge),
      ],
    );
  }
}
