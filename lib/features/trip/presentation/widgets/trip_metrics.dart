import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/trip_route.dart';

class TripMetrics extends StatelessWidget {
  const TripMetrics({
    super.key,
    required this.route,
    required this.travelled,
    required this.isLive,
    required this.showProgress,
  });

  final TripRoute route;
  final double travelled;
  final bool isLive;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final progress = route.length == 0 ? 1.0 : travelled / route.length;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: isLive ? 1 : 0.5,
      child: Column(
        spacing: 14,
        children: [
          Row(
            spacing: 12,
            children: [
              _Metric(
                icon: Icons.schedule_rounded,
                label: 'الوصول خلال',
                value: formatDuration(route.remainingDuration(travelled)),
              ),
              _Metric(
                icon: Icons.route_rounded,
                label: 'المسافة المتبقية',
                value: formatDistance(route.remainingDistance(travelled)),
              ),
            ],
          ),
          if (showProgress)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(seconds: 1),
              builder: (_, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                backgroundColor: AppColors.outline,
              ),
            ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          spacing: 10,
          children: [
            Icon(icon, color: AppColors.primary),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
