// =============================================================================
// OMNI-GÉNESIS — AppRouter (GoRouter) — ROUTER FINAL
// 8 rutas activas: M1 Landing · M2 Checkout · M3 Onboarding · M4 Partners/Dashboard
// Patente INAPI N° 2026-01041
// =============================================================================

import 'package:go_router/go_router.dart';
import '../../features/clinical_onboarding/presentation/landing_page.dart';
import '../../features/checkout/checkout_page.dart';
import '../../features/payment_result/payment_success_page.dart';
import '../../features/payment_result/payment_cancel_page.dart';
import '../../features/onboarding/onboarding_page.dart';
import '../../features/onboarding/onboarding_success_page.dart';
import '../../features/partners/partners_page.dart';
import '../../features/dashboard/dashboard_page.dart';
import '../../features/gemelo_digital/gemelo_digital_page.dart';
import '../../core/models/plan_model.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // ── M1: Landing ──────────────────────────────────────────────────────────
    GoRoute(
      path: '/',
      builder: (context, state) => const LandingPage(),
    ),

    // ── M2: Checkout Stripe ───────────────────────────────────────────────────
    GoRoute(
      path: '/checkout',
      builder: (context, state) {
        final plan = state.extra as PlanModel;
        return CheckoutPage(plan: plan);
      },
    ),
    GoRoute(
      path: '/payment-success',
      builder: (context, state) {
        final sessionId = state.uri.queryParameters['session_id'] ?? '';
        return PaymentSuccessPage(sessionId: sessionId);
      },
    ),
    GoRoute(
      path: '/payment-cancel',
      builder: (context, state) => const PaymentCancelPage(),
    ),

    // ── M3: Onboarding Genético ───────────────────────────────────────────────
    GoRoute(
      path: '/onboarding',
      builder: (context, state) {
        final sessionId = state.uri.queryParameters['session_id'] ?? '';
        return OnboardingPage(sessionId: sessionId);
      },
    ),
    GoRoute(
      path: '/onboarding-success',
      builder: (context, state) {
        final profileId = (state.extra as String?) ?? 'OMNI-GENESIS';
        return OnboardingSuccessPage(profileId: profileId);
      },
    ),

    // ── M4: Partners + Dashboard ──────────────────────────────────────────────
    GoRoute(
      path: '/partners',
      builder: (context, state) => const PartnersPage(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardPage(),
    ),

    // ── M5: Gemelo Digital (Quirófano Digital) ────────────────────────────────
    GoRoute(
      path: '/gemelo-digital',
      builder: (context, state) => const GemeloDigitalPage(),
    ),
  ],
);
