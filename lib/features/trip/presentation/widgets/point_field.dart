import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/place.dart';
import '../bloc/trip_bloc.dart';

class PointField extends StatelessWidget {
  const PointField({
    super.key,
    required this.point,
    required this.place,
    required this.isActive,
    required this.isEnabled,
  });

  final TripPoint point;
  final Place? place;
  final bool isActive;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (label, icon, color) = switch (point) {
      TripPoint.pickup => ('نقطة الانطلاق', Icons.trip_origin, Colors.green),
      TripPoint.destination => ('الوجهة', Icons.location_on, Colors.red),
    };

    return ListTile(
      dense: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive ? colors.primary : colors.outlineVariant,
          width: isActive ? 2 : 1,
        ),
      ),
      leading: Icon(icon, color: color),
      title: Text(label),
      subtitle: Text(
        _description,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: isEnabled
          ? () => context.read<TripBloc>().add(PointEditRequested(point))
          : null,
    );
  }

  String get _description => switch (place) {
    null => isActive ? 'اضغط على الخريطة للاختيار' : 'لم تُحدد بعد',
    Place(:final name?) => name,
    Place(:final location) => formatCoordinates(location),
  };
}
