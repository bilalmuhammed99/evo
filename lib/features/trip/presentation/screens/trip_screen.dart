import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/trip_bloc.dart';
import '../widgets/connection_banner.dart';
import '../widgets/trip_map.dart';
import '../widgets/trip_panel.dart';

class TripScreen extends StatelessWidget {
  const TripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<TripBloc, TripState>(
        listenWhen: (_, current) => current.notice != null,
        listener: _showNotice,
        child: const Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  TripMap(),
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConnectionBanner(),
                  ),
                ],
              ),
            ),
            TripPanel(),
          ],
        ),
      ),
    );
  }

  void _showNotice(BuildContext context, TripState state) {
    final message = switch (state.notice!) {
      TripNotice.outsideRiyadh => 'اختر نقطة داخل مدينة الرياض',
      TripNotice.pointsTooClose => 'نقطة الانطلاق والوجهة متقاربتان جدًا',
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
