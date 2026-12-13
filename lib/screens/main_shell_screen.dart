import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:prvaapk/consts/app_routes.dart';
import 'package:prvaapk/providers/auth_provider.dart';

/// Glavna navigaciona skoljka sa donjim NavigationBar-om prilagodjenim ulozi.
class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final location = GoRouterState.of(context).matchedLocation;

    final tabs = <_NavTabItem>[
      const _NavTabItem(
        route: AppRoutes.home,
        icon: Icons.explore_outlined,
        selectedIcon: Icons.explore_rounded,
        label: 'Dogadjaji',
      ),
      if (auth.isAuthenticated)
        const _NavTabItem(
          route: AppRoutes.myEvents,
          icon: Icons.event_note_outlined,
          selectedIcon: Icons.event_note_rounded,
          label: 'Moji',
        ),
      const _NavTabItem(
        route: AppRoutes.profile,
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        label: 'Profil',
      ),
      if (auth.isAdmin)
        const _NavTabItem(
          route: AppRoutes.admin,
          icon: Icons.admin_panel_settings_outlined,
          selectedIcon: Icons.admin_panel_settings_rounded,
          label: 'Admin',
        ),
    ];

    int currentIndex = tabs.indexWhere((tab) => tab.route == location);
    if (currentIndex < 0) currentIndex = 0;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          context.go(tabs[index].route);
        },
        destinations: tabs
            .map(
              (t) => NavigationDestination(
                icon: Icon(t.icon),
                selectedIcon: Icon(t.selectedIcon),
                label: t.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _NavTabItem {
  const _NavTabItem({
    required this.route,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final String route;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
