import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:burgerking/core/constants/app_routes.dart';
import 'package:burgerking/features/auth/providers/auth_provider.dart';
import 'package:burgerking/features/auth/screens/onboarding_screen.dart';
import 'package:burgerking/features/auth/screens/login_screen.dart';
import 'package:burgerking/features/auth/screens/register_screen.dart';
import 'package:burgerking/features/auth/screens/forgot_password_screen.dart';
import 'package:burgerking/features/menu/screens/home_screen.dart';
import 'package:burgerking/features/menu/screens/category_screen.dart';
import 'package:burgerking/features/menu/screens/product_detail_screen.dart';
import 'package:burgerking/features/cart/screens/cart_screen.dart';
import 'package:burgerking/features/cart/screens/checkout_screen.dart';
import 'package:burgerking/features/orders/screens/order_history_screen.dart';
import 'package:burgerking/features/profile/screens/profile_screen.dart';
import 'package:burgerking/features/profile/screens/settings_screen.dart';
import 'package:burgerking/features/profile/screens/admin_screen.dart';

import 'package:burgerking/core/constants/app_colors.dart';
import 'package:burgerking/core/constants/app_strings.dart';

class NavigationService {
  NavigationService._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter router(AuthProvider authProvider) {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: AppRoutes.onboarding,
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isAuth = authProvider.isAuthenticated;
        final isInitialized = authProvider.isInitialized;
        final currentPath = state.matchedLocation;

        // Wait for auth state to initialize
        if (!isInitialized) return null;

        if (currentPath == '/') {
          return isAuth ? AppRoutes.home : AppRoutes.login;
        }

        final isAuthRoute = currentPath == AppRoutes.login ||
            currentPath == AppRoutes.register ||
            currentPath == AppRoutes.forgotPassword ||
            currentPath == AppRoutes.onboarding;

        if (!isAuth && !isAuthRoute) return AppRoutes.login;
        if (isAuth && isAuthRoute) return AppRoutes.home;

        return null;
      },
      routes: [
        // ── Auth Routes ────────────────────────────────────────────
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (_, _) => const OnboardingScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (_, _) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (_, _) => const RegisterScreen(),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (_, _) => const ForgotPasswordScreen(),
        ),

        // ── Shell Route with Bottom Nav ────────────────────────────
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) =>
              _MainShell(child: child),
          routes: [
            GoRoute(
              path: AppRoutes.home,
              pageBuilder: (_, _) => const NoTransitionPage(
                child: HomeScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.cart,
              pageBuilder: (_, _) => const NoTransitionPage(
                child: CartScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.orders,
              pageBuilder: (_, _) => const NoTransitionPage(
                child: OrderHistoryScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.profile,
              pageBuilder: (_, _) => const NoTransitionPage(
                child: ProfileScreen(),
              ),
            ),
          ],
        ),

        // ── Full-screen Routes ─────────────────────────────────────
        GoRoute(
          path: AppRoutes.category,
          builder: (_, state) =>
              CategoryScreen(categoryId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.productDetail,
          builder: (_, state) =>
              ProductDetailScreen(productId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.checkout,
          builder: (_, _) => const CheckoutScreen(),
        ),
        GoRoute(
          path: AppRoutes.settings,
          builder: (_, _) => const SettingsScreen(),
        ),
        GoRoute(
          path: AppRoutes.admin,
          builder: (_, _) => const AdminScreen(),
        ),
      ],
    );
  }
}

/// Shell with bottom navigation bar
class _MainShell extends StatelessWidget {
  final Widget child;
  const _MainShell({required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/cart')) return 1;
    if (location.startsWith('/orders')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _currentIndex(context);


    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: idx,
          onTap: (i) {
            switch (i) {
              case 0:
                context.go(AppRoutes.home);
              case 1:
                context.go(AppRoutes.cart);
              case 2:
                context.go(AppRoutes.orders);
              case 3:
                context.go(AppRoutes.profile);
            }
          },
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: AppStrings.home,
            ),
            BottomNavigationBarItem(
              icon: Badge(
                label: Consumer<CartBadgeNotifier>(
                  builder: (_, notifier, _) =>
                      Text('${notifier.count}'),
                ),
                isLabelVisible: context.watch<CartBadgeNotifier>().count > 0,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
              activeIcon: Badge(
                label: Consumer<CartBadgeNotifier>(
                  builder: (_, notifier, _) =>
                      Text('${notifier.count}'),
                ),
                isLabelVisible: context.watch<CartBadgeNotifier>().count > 0,
                child: const Icon(Icons.shopping_cart),
              ),
              label: AppStrings.cart,
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: AppStrings.orders,
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: AppStrings.profile,
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple notifier to share cart count without coupling to CartProvider in the shell
class CartBadgeNotifier extends ChangeNotifier {
  int _count = 0;
  int get count => _count;

  void update(int newCount) {
    if (_count != newCount) {
      _count = newCount;
      notifyListeners();
    }
  }
}
