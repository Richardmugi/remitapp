import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/splash_screen.dart';
import '../../features/auth/presentation/pages/onboarding_screen.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/auth/presentation/pages/register_screen.dart';
import '../../features/auth/presentation/pages/otp_verification_screen.dart';
import '../../features/auth/presentation/pages/pin_setup_screen.dart';
import '../../features/home/presentation/pages/main_shell.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/send_money/presentation/pages/send_money_screen.dart';
import '../../features/send_money/presentation/pages/select_country_screen.dart';
import '../../features/send_money/presentation/pages/delivery_method_screen.dart';
import '../../features/send_money/presentation/pages/review_transfer_screen.dart';
import '../../features/send_money/presentation/pages/payment_method_screen.dart';
import '../../features/send_money/presentation/pages/transfer_success_screen.dart';
import '../../features/send_money/presentation/bloc/send_money_state.dart';
import '../../features/recipients/presentation/pages/recipients_screen.dart';
import '../../features/recipients/presentation/pages/add_recipient_screen.dart';
import '../../features/recipients/presentation/pages/recipient_detail_screen.dart';
import '../../features/recipients/domain/entities/recipient_entity.dart';
import '../../features/transactions/presentation/pages/transactions_screen.dart';
import '../../features/transactions/presentation/pages/transaction_detail_screen.dart';
import '../../features/transactions/presentation/pages/receipt_screen.dart';
import '../../features/transactions/domain/entities/transaction_entity.dart';
import '../../features/exchange_rate/presentation/pages/exchange_rate_screen.dart';
import '../../features/exchange_rate/presentation/bloc/exchange_rate_cubit.dart';
import '../../features/notifications/presentation/pages/notifications_screen.dart';
import '../../features/notifications/presentation/bloc/notifications_cubit.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../features/profile/presentation/bloc/profile_cubit.dart';
import '../../features/settings/presentation/pages/settings_screen.dart';
import '../../features/security/presentation/pages/security_screen.dart';
import '../../features/security/presentation/pages/change_pin_screen.dart';
import '../../features/security/presentation/bloc/security_cubit.dart';
import '../../features/kyc/presentation/pages/kyc_screen.dart';
import '../../features/kyc/presentation/pages/document_upload_screen.dart';
import '../../features/kyc/presentation/bloc/kyc_cubit.dart';
import '../../features/support/presentation/pages/support_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: false,
    routes: [
      // ── Auth ────────────────────────────────────────────────────────────
      GoRoute(
        path: '/',
        pageBuilder: (_, __) => const NoTransitionPage(child: SplashScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (_, __) => _slide(const OnboardingScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (_, __) => _slide(const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (_, __) => _slide(const RegisterScreen()),
      ),
      GoRoute(
        path: '/otp',
        pageBuilder: (context, state) {
          final phone = state.uri.queryParameters['phone'] ?? '';
          return _slide(OtpVerificationScreen(phoneNumber: phone));
        },
      ),
      GoRoute(
        path: '/setup-pin',
        pageBuilder: (_, __) => _slide(const PinSetupScreen()),
      ),

      // ── Shell (bottom nav) ──────────────────────────────────────────────
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (_, __, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (_, __) => const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: '/send',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SendMoneyScreen()),
          ),
          GoRoute(
            path: '/transactions',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: TransactionsScreen()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (_, __) => NoTransitionPage(
              child: BlocProvider(
                create: (_) => ProfileCubit(),
                child: const ProfileScreen(),
              ),
            ),
          ),
        ],
      ),

      // ── Send Money ──────────────────────────────────────────────────────
      GoRoute(
        path: '/select-country',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(const SelectCountryScreen()),
      ),
      GoRoute(
        path: '/delivery-method',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(const DeliveryMethodScreen()),
      ),
      GoRoute(
        path: '/payment-method',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(const PaymentMethodScreen()),
      ),
      GoRoute(
        path: '/review-transfer',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(const ReviewTransferScreen()),
      ),
      GoRoute(
        path: '/transfer-success',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final success = state.extra as SendMoneySuccess;
          return _fade(TransferSuccessScreen(successState: success));
        },
      ),

      // ── Recipients ──────────────────────────────────────────────────────
      GoRoute(
        path: '/recipients',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(const RecipientsScreen()),
      ),
      GoRoute(
        path: '/add-recipient',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(const AddRecipientScreen()),
      ),
      GoRoute(
        path: '/recipients/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final recipient = state.extra as RecipientEntity;
          return _slide(RecipientDetailScreen(recipient: recipient));
        },
      ),

      // ── Transactions ────────────────────────────────────────────────────
      GoRoute(
        path: '/transactions/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final transaction = state.extra as TransactionEntity;
          return _slide(TransactionDetailScreen(transaction: transaction));
        },
      ),
      GoRoute(
        path: '/receipt/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final transaction = state.extra as TransactionEntity;
          return _slide(ReceiptScreen(transaction: transaction));
        },
      ),

      // ── Exchange Rate ───────────────────────────────────────────────────
      GoRoute(
        path: '/exchange-rate',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(
          BlocProvider(
            create: (_) => ExchangeRateCubit(),
            child: const ExchangeRateScreen(),
          ),
        ),
      ),

      // ── Notifications ───────────────────────────────────────────────────
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(
          BlocProvider(
            create: (_) => NotificationsCubit(),
            child: const NotificationsScreen(),
          ),
        ),
      ),

      // ── Settings ────────────────────────────────────────────────────────
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(const SettingsScreen()),
      ),

      // ── Security ────────────────────────────────────────────────────────
      GoRoute(
        path: '/security',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(
          BlocProvider(
            create: (_) => SecurityCubit(),
            child: const SecurityScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/change-pin',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(const ChangePinScreen()),
      ),

      // ── KYC ─────────────────────────────────────────────────────────────
      GoRoute(
        path: '/kyc',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(
          BlocProvider(create: (_) => KycCubit(), child: const KycScreen()),
        ),
        routes: [
          GoRoute(
            path: 'document-upload',
            parentNavigatorKey: _rootNavigatorKey,
            pageBuilder: (_, __) => _slide(const DocumentUploadScreen()),
          ),
        ],
      ),

      // ── Support ─────────────────────────────────────────────────────────
      GoRoute(
        path: '/support',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, __) => _slide(const SupportScreen()),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Color(0xFF0A2463)),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(state.error?.toString() ?? ''),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );

  static CustomTransitionPage<void> _slide(Widget child) {
    return CustomTransitionPage(
      child: child,
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
          child: child,
        );
      },
    );
  }

  static CustomTransitionPage<void> _fade(Widget child) {
    return CustomTransitionPage(
      child: child,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}
