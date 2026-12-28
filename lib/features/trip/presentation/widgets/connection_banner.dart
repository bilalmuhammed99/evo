import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/trip_bloc.dart';

class ConnectionBanner extends StatelessWidget {
  const ConnectionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final isConnected = context.select(
      (TripBloc bloc) => bloc.state.isConnected,
    );
    final colors = Theme.of(context).colorScheme;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: isConnected
          ? const SizedBox.shrink()
          : SafeArea(
              child: Card(
                margin: const EdgeInsets.all(16),
                color: colors.errorContainer,
                child: ListTile(
                  leading: Icon(Icons.wifi_off, color: colors.onErrorContainer),
                  title: const Text('انقطع الاتصال بالكابتن'),
                  subtitle: const Text('نعرض آخر موقع معروف حتى يعود الاتصال'),
                  textColor: colors.onErrorContainer,
                ),
              ),
            ),
    );
  }
}
