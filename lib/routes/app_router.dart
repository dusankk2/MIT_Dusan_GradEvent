import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:prvaapk/consts/app_routes.dart';
import 'package:prvaapk/providers/auth_provider.dart';
import 'package:prvaapk/screens/admin_dashboard_screen.dart';
import 'package:prvaapk/screens/create_edit_event_screen.dart';
import 'package:prvaapk/screens/event_details_screen.dart';
import 'package:prvaapk/screens/home_screen.dart';
import 'package:prvaapk/screens/login_screen.dart';
import 'package:prvaapk/screens/main_shell_screen.dart';
import 'package:prvaapk/screens/my_events_screen.dart';
import 'package:prvaapk/screens/profile_screen.dart';
import 'package:prvaapk/screens/register_screen.dart';
import 'package:prvaapk/widgets/empty_state_widget.dart';

/// Deklarativno rutiranje i zastita ekrana prema ulozi korisnika (go_router).
class AppRouter {
  AppRouter({required AuthProvider authProvider})
      : _authProvider = authProvider;

  final AuthProvider _authProvider;

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: _authProvider,
    redirect: _handleRedirect,
    routes: [
      ShellRoute(
        builder: (context, state, child) => MainShellScreen(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.myEvents,
            builder: (context, state) => const MyEventsScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.admin,
            builder: (context, state) => const AdminDashboardScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      // /events/create mora biti pre /events/:id da "create" ne bi bilo tretirano kao id.
      GoRoute(
        path: AppRoutes.createEvent,
        builder: (context, state) => const CreateEditEventScreen(),
      ),
      GoRoute(
        path: '/events/:id',
        builder: (context, state) => EventDetailsScreen(
          eventId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/events/:id/edit',
        builder: (context, state) => CreateEditEventScreen(
          eventId: state.pathParameters['id'],
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Stranica nije pronadjena')),
      body: EmptyStateWidget(
        icon: Icons.wrong_location_outlined,
        title: 'Ruta ne postoji',
        subtitle: 'Trazeni ekran nije pronadjen u aplikaciji.',
        actionLabel: 'Nazad na pocetnu',
        onAction: () => context.go(AppRoutes.home),
      ),
    ),
  );

  String? _handleRedirect(BuildContext context, GoRouterState state) {
    final location = state.matchedLocation;
    final isLoggedIn = _authProvider.isAuthenticated;
    final isAdmin = _authProvider.isAdmin;

    // Zastita administratorskog panela: pristup samo za Administratora.
    if (location == AppRoutes.admin && !isAdmin) {
      return AppRoutes.home;
    }

    // Zastita ruta za kreiranje, izmenu i pregled sopstvenih dogadjaja.
    final requiresAuth = location == AppRoutes.myEvents ||
        location == AppRoutes.createEvent ||
        location.endsWith('/edit');
    if (requiresAuth && !isLoggedIn) {
      return AppRoutes.login;
    }

    // Prijavljen korisnik ne treba da ostane na ekranu prijave/registracije.
    if (isLoggedIn &&
        (location == AppRoutes.login || location == AppRoutes.register)) {
      return AppRoutes.home;
    }

    return null;
  }
}
