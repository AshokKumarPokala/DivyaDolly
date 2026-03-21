import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/order_model.dart';
import '../models/store_model.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/otp_screen.dart';
import '../screens/auth/profile_setup_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/category/category_listing_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/main_shell.dart';
import '../screens/orders/order_confirmation_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/orders/request_service_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/admin/admin_panel_screen.dart';
import '../screens/store/store_detail_screen.dart';

class AppRoutes {
  AppRoutes._();

  // Shell (bottom nav) routes
  static const String home = '/';
  static const String cart = '/cart';
  static const String orders = '/orders';
  static const String profile = '/profile';

  // Auth routes
  static const String login = '/login';
  static const String otp = '/otp';
  static const String profileSetup = '/profile-setup';

  // Feature routes (no bottom nav)
  static const String category = '/category';
  static const String storeDetail = '/store';
  static const String requestService = '/request-service';
  static const String orderConfirmation = '/order-confirmation';
  static const String admin = '/admin';
}

GoRouter buildAppRouter(AuthProvider authProvider) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: authProvider,
    redirect: (BuildContext context, GoRouterState state) {
      final isAuthenticated = authProvider.isAuthenticated;
      final isProfileComplete = authProvider.isProfileComplete;
      final loc = state.matchedLocation;

      final isOnAuth = loc == AppRoutes.login ||
          loc == AppRoutes.otp ||
          loc == AppRoutes.profileSetup;

      if (!isAuthenticated && !isOnAuth) return AppRoutes.login;

      if (isAuthenticated && !isProfileComplete &&
          loc != AppRoutes.profileSetup) {
        return AppRoutes.profileSetup;
      }

      if (isAuthenticated && isProfileComplete && isOnAuth) {
        return AppRoutes.home;
      }

      // Block non-admins from accessing admin route
      if (isAuthenticated && loc == AppRoutes.admin &&
          !(authProvider.user?.isAdmin ?? false)) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      // ── Auth ───────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (_, s) => OTPScreen(phoneNumber: s.extra as String? ?? ''),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        builder: (_, s) =>
            ProfileSetupScreen(phoneNumber: s.extra as String? ?? ''),
      ),

      // ── Full-screen feature routes (no bottom nav) ─────────────────────
      GoRoute(
        path: AppRoutes.category,
        builder: (_, s) {
          final extra = s.extra as Map<String, String>? ?? {};
          return CategoryListingScreen(
            categoryName: extra['name'] ?? '',
            categoryEmoji: extra['emoji'] ?? '',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.storeDetail,
        builder: (_, s) => StoreDetailScreen(store: s.extra as Store),
      ),
      GoRoute(
        path: AppRoutes.requestService,
        builder: (_, s) {
          final extra = s.extra as Map<String, String>? ?? {};
          return RequestServiceScreen(
            serviceName: extra['name'] ?? '',
            serviceEmoji: extra['emoji'] ?? '',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.orderConfirmation,
        builder: (_, s) =>
            OrderConfirmationScreen(order: s.extra as OrderModel),
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (_, __) => const CartScreen(),
      ),

      // ── Full-screen admin panel (outside shell, no bottom nav) ─────────
      GoRoute(
        path: AppRoutes.admin,
        builder: (_, __) => const AdminPanelScreen(),
      ),

      // ── Main app shell (bottom nav) ────────────────────────────────────
      ShellRoute(
        builder: (_, __, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (_, __) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (_, __) => const OrdersScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
}
