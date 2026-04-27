// =============================================================================
// OMNI-GÉNESIS — App Root  (v2 — con UserBloc global + routing completo)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_router.dart';
import 'core/blocs/user/user_bloc.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/clinical_onboarding/presentation/pages/clinical_onboarding_screen.dart';
import 'features/hardware_sync/presentation/pages/hardware_sync_screen.dart';
import 'features/marketplace/presentation/screens/marketplace_gps_screen.dart';
import 'features/metabolic_dashboard/presentation/pages/metabolic_dashboard_screen.dart';

class OmniGenesisApp extends StatelessWidget {
  const OmniGenesisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<UserBloc>(
      create: (_) => UserBloc(),
      child: MaterialApp(
        title:                    AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme:                    AppTheme.deepTech,
        initialRoute:             AppRoutes.onboarding,
        routes: {
          AppRoutes.onboarding: (_) => const ClinicalOnboardingScreen(),
          AppRoutes.hardwareSync: (_) => const HardwareSyncScreen(),
          AppRoutes.dashboard: (context) => MetabolicDashboardScreen(
                onNavigateToMarketplace: () =>
                    Navigator.pushNamed(context, AppRoutes.marketplace),
              ),
          AppRoutes.marketplace: (_) => const MarketplaceGpsScreen(),
        },
      ),
    );
  }
}
