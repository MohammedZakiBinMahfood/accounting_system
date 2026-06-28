import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../modules/shared/layout/app_shell.dart';
import '../modules/shared/layout/dashboard_page.dart';
import '../modules/customers/pages/customers_page.dart';
import '../modules/auth/pages/login_page.dart';
import '../modules/auth/provider/auth_provider.dart';

import '../modules/transactions/pages/transactions_page.dart';

import '../modules/reports/pages/customer_statement_page.dart';
import '../modules/settings/pages/company_settings_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isAuth = authState.value != null;
      final isLoginRoute = state.matchedLocation == '/login';

      if (authState.isLoading) return null;

      if (!isAuth && !isLoginRoute) {
        return '/login';
      }

      if (isAuth && isLoginRoute) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: '/customers',
            builder: (context, state) => const CustomersPage(),
          ),
          GoRoute(
            path: '/transactions',
            builder: (context, state) => const TransactionsPage(),
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const CustomerStatementPage(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const CompanySettingsPage(),
          ),
        ],
      ),
    ],
  );
});
