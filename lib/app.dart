import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'features/trip/presentation/bloc/trip_bloc.dart';
import 'features/trip/presentation/screens/trip_screen.dart';

class App extends StatelessWidget {
  const App({super.key, required this.createTripBloc});

  final TripBloc Function() createTripBloc;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تتبع الرحلة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.light,
      home: BlocProvider(
        create: (_) => createTripBloc(),
        child: const TripScreen(),
      ),
    );
  }
}
