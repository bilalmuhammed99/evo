import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../bloc/trip_bloc.dart';

class TripHeader extends StatelessWidget {
  const TripHeader({super.key, required this.state});

  final TripState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (title, subtitle) = _texts;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (state.pickup != null && state.status != TripStatus.arrived)
          IconButton.filledTonal(
            tooltip: 'إلغاء',
            onPressed: () => context.read<TripBloc>().add(const TripReset()),
            icon: const Icon(Icons.close_rounded),
          ),
      ],
    );
  }

  (String, String) get _texts => switch (state.status) {
    TripStatus.selecting => switch (state.activePoint) {
      TripPoint.destination => ('إلى أين؟', 'اضغط على الخريطة لتحديد الوجهة'),
      _ => ('من أين تنطلق؟', 'اضغط على الخريطة لتحديد نقطة الانطلاق'),
    },
    TripStatus.loadingRoute => ('لحظات...', 'نبحث عن أفضل طريق'),
    TripStatus.routeReady => ('المسار جاهز', 'اضغط على أي نقطة لتعديلها'),
    TripStatus.routeFailed => ('تعذر تحديد المسار', _failureMessage),
    TripStatus.tracking when !state.isConnected => (
      'بانتظار عودة الاتصال',
      'المسافة والوقت حسب آخر تحديث',
    ),
    TripStatus.tracking => ('الكابتن في الطريق', 'يتحدث الموقع مباشرة'),
    TripStatus.arrived => ('وصل الكابتن', 'اكتملت الرحلة بنجاح'),
  };

  String get _failureMessage => switch (state.failure) {
    NetworkFailure() => 'تحقق من اتصالك بالإنترنت',
    NoRouteFailure() => 'لا يوجد طريق بين النقطتين',
    _ => 'حدث خطأ، حاول مرة أخرى',
  };
}
