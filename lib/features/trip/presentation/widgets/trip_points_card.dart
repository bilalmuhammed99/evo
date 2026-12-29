import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/place.dart';
import '../bloc/trip_bloc.dart';

class TripPointsCard extends StatelessWidget {
  const TripPointsCard({super.key, required this.state});

  final TripState state;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.outline),
      ),
      child: Column(
        children: [
          _buildRow(context, TripPoint.pickup),
          const Divider(height: 1, indent: 52, color: AppColors.outline),
          _buildRow(context, TripPoint.destination),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, TripPoint point) => _PointRow(
    point: point,
    place: state.placeOf(point),
    isActive: state.canEditPoints && state.activePoint == point,
    onTap: state.canEditPoints
        ? () => context.read<TripBloc>().add(PointEditRequested(point))
        : null,
  );
}

class _PointRow extends StatelessWidget {
  const _PointRow({
    required this.point,
    required this.place,
    required this.isActive,
    required this.onTap,
  });

  final TripPoint point;
  final Place? place;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (point) {
      TripPoint.pickup => (
        'نقطة الانطلاق',
        Icons.trip_origin_rounded,
        AppColors.pickup,
      ),
      TripPoint.destination => (
        'الوجهة',
        Icons.location_on_rounded,
        AppColors.destination,
      ),
    };

    return ListTile(
      dense: true,
      horizontalTitleGap: 12,
      tileColor: isActive ? AppColors.surface : null,
      leading: Icon(icon, color: color),
      title: Text(label, style: const TextStyle(color: AppColors.muted)),
      subtitle: Text(
        _description,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.ink,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: onTap == null || place == null
          ? null
          : const Icon(Icons.edit_outlined, size: 18, color: AppColors.muted),
      onTap: onTap,
    );
  }

  String get _description => switch (place) {
    null => 'حدد من الخريطة',
    Place(:final name?) => name,
    Place(:final location) => formatCoordinates(location),
  };
}
