import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../bloc/trip_bloc.dart';

class ConnectionBanner extends StatelessWidget {
  const ConnectionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final (isConnected, status) = context.select(
      (TripBloc bloc) => (bloc.state.isConnected, bloc.state.status),
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween(
          begin: const Offset(0, -1),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: isConnected
          ? const SizedBox.shrink()
          : SafeArea(
              child: Card(
                margin: const EdgeInsets.all(16),
                elevation: 6,
                shadowColor: Colors.black26,
                color: AppColors.warningSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ListTile(
                  leading: const Icon(Icons.wifi_off_rounded),
                  iconColor: AppColors.warning,
                  textColor: AppColors.warning,
                  title: const Text(
                    'لا يوجد اتصال بالإنترنت',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    status == TripStatus.tracking
                        ? 'نعرض آخر موقع معروف للسيارة حتى يعود الاتصال'
                        : 'سنكمل تلقائيًا عند عودة الاتصال',
                  ),
                ),
              ),
            ),
    );
  }
}
