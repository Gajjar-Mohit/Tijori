import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/billing/presentation/bills_list_screen.dart';
import '../features/billing/presentation/confirm_bill_screen.dart';
import '../features/billing/presentation/counter_screen.dart';
import '../features/billing/presentation/edit_bill_screen.dart';
import '../features/billing/presentation/manual_entry_screen.dart';
import '../features/billing/presentation/saved_bill_screen.dart';
import '../features/expenses/presentation/expenses_screen.dart';
import '../features/hisaab/presentation/hisaab_screen.dart';
import '../features/khata/presentation/customer_ledger_screen.dart';
import '../features/khata/presentation/khata_screen.dart';
import '../features/onboarding/presentation/auth_screen.dart';
import '../features/onboarding/presentation/first_run_screen.dart';
import '../features/onboarding/presentation/store_setup_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/stock/presentation/new_stock_screen.dart';
import '../features/stock/presentation/order_list_screen.dart';
import '../features/stock/presentation/stock_screen.dart';
import '../features/voice/presentation/listening_screen.dart';
import 'app_providers.dart';
import 'scaffold_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Read once so changing language/store/settings never resets navigation.
  final settings =
      ref.read(settingsStreamProvider).value ??
      ref.read(initialSettingsProvider);
  final onboardingDone = settings?.onboardingDone ?? true;
  final isAuthenticated = settings?.isAuthenticated ?? true;
  final hasActiveStore =
      settings == null ||
      (settings.activeStoreId != null && settings.activeStoreId!.isNotEmpty);

  final initialLocation = !onboardingDone
      ? '/first-run'
      : (!isAuthenticated
            ? '/auth'
            : (!hasActiveStore ? '/store-setup' : '/counter'));

  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/first-run',
        builder: (context, state) => const FirstRunScreen(),
      ),
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      GoRoute(
        path: '/store-setup',
        builder: (context, state) => const StoreSetupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/counter',
                builder: (context, state) => const CounterScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stock',
                builder: (context, state) => const StockScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/khata',
                builder: (context, state) => const KhataScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/hisaab',
                builder: (context, state) => HisaabScreen(
                  autoSpeak: state.uri.queryParameters['speak'] == '1',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/listening',
        builder: (context, state) {
          final mode = state.uri.queryParameters['mode'];
          return ListeningScreen(initialScenarioId: mode);
        },
      ),
      GoRoute(
        path: '/manual-entry',
        builder: (context, state) {
          final offline = state.uri.queryParameters['offline'] == '1';
          return ManualEntryScreen(showOfflineBanner: offline);
        },
      ),
      GoRoute(
        path: '/confirm',
        builder: (context, state) => const ConfirmBillScreen(),
      ),
      GoRoute(
        path: '/saved/:billId',
        builder: (context, state) {
          final billId = state.pathParameters['billId'] ?? '';
          return SavedBillScreen(billId: billId);
        },
      ),
      GoRoute(
        path: '/bills',
        builder: (context, state) => const BillsListScreen(),
      ),
      GoRoute(
        path: '/bills/:billId',
        builder: (context, state) {
          final billId = state.pathParameters['billId'] ?? '';
          return EditBillScreen(billId: billId);
        },
      ),
      GoRoute(
        path: '/stock/new',
        builder: (context, state) => const NewStockScreen(),
      ),
      GoRoute(
        path: '/stock/orders',
        builder: (context, state) => const OrderListScreen(),
      ),
      GoRoute(
        path: '/khata/:customerId',
        builder: (context, state) {
          final customerId = state.pathParameters['customerId'] ?? '';
          return CustomerLedgerScreen(customerId: customerId);
        },
      ),
      GoRoute(
        path: '/expenses',
        builder: (context, state) => const ExpensesScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});
