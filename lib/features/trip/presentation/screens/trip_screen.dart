import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/trip_bloc.dart';
import '../map/trip_map.dart';
import '../widgets/connection_banner.dart';
import '../widgets/trip_panel.dart';

class TripScreen extends StatefulWidget {
  const TripScreen({super.key});

  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen> {
  final _panelKey = GlobalKey();
  double _panelHeight = 0;

  @override
  void initState() {
    super.initState();
    _measurePanel();
  }

  void _measurePanel() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final height = _panelKey.currentContext?.size?.height;
      if (mounted && height != null && height != _panelHeight) {
        setState(() => _panelHeight = height);
      }
    });
  }

  void _showNotice(BuildContext context, TripState state) {
    final message = switch (state.notice!) {
      TripNotice.outsideRiyadh => 'اختر نقطة داخل مدينة الرياض',
      TripNotice.pointsTooClose => 'نقطة الانطلاق والوجهة متقاربتان جدًا',
      TripNotice.connectionRestored => 'عاد الاتصال بالإنترنت',
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
          margin: EdgeInsets.fromLTRB(16, 0, 16, _panelHeight + 12),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: BlocListener<TripBloc, TripState>(
          listenWhen: (_, current) => current.notice != null,
          listener: _showNotice,
          child: Stack(
            children: [
              TripMap(
                padding: EdgeInsets.only(
                  top: MediaQuery.paddingOf(context).top,
                  bottom: _panelHeight,
                ),
              ),
              const Align(
                alignment: Alignment.topCenter,
                child: ConnectionBanner(),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: NotificationListener<SizeChangedLayoutNotification>(
                  onNotification: (_) {
                    _measurePanel();
                    return true;
                  },
                  child: SizeChangedLayoutNotifier(
                    child: TripPanel(key: _panelKey),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
