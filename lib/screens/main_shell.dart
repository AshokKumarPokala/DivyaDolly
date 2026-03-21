import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../theme/app_colors.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  static const _baseTabs = [
    _Tab(Icons.home_outlined, Icons.home_rounded, 'Home', '/'),
    _Tab(Icons.shopping_cart_outlined, Icons.shopping_cart_rounded, 'Cart', '/cart'),
    _Tab(Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Orders', '/orders'),
    _Tab(Icons.person_outline_rounded, Icons.person_rounded, 'Profile', '/profile'),
  ];

  static const _adminTab = _Tab(
    Icons.admin_panel_settings_outlined,
    Icons.admin_panel_settings_rounded,
    'Admin',
    '/admin',
  );

  int _indexFor(String location, bool isAdmin) {
    if (location.startsWith('/cart')) return 1;
    if (location.startsWith('/orders')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final cartCount = context.watch<CartProvider>().itemCount;
    final user = context.watch<AuthProvider>().user;
    final isAdmin = user?.isAdmin ?? false;

    final tabs = isAdmin ? [..._baseTabs, _adminTab] : _baseTabs;
    final current = _indexFor(location, isAdmin);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardBackground,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(tabs.length, (i) {
                final t = tabs[i];
                final sel = i == current;
                final showBadge = i == 1 && cartCount > 0;

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.go(t.route),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(
                              sel ? t.activeIcon : t.icon,
                              size: 22,
                              color: sel
                                  ? AppColors.textPrimary
                                  : AppColors.textHint,
                            ),
                            if (showBadge)
                              Positioned(
                                top: -4,
                                right: -6,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: const BoxDecoration(
                                    color: AppColors.error,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      cartCount > 9 ? '9+' : '$cartCount',
                                      style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          t.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                sel ? FontWeight.w600 : FontWeight.w400,
                            color: sel
                                ? AppColors.textPrimary
                                : AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;
  const _Tab(this.icon, this.activeIcon, this.label, this.route);
}
