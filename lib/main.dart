import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prvaapk/consts/app_constants.dart';
import 'package:prvaapk/consts/theme_data.dart';
import 'package:prvaapk/providers/admin_provider.dart';
import 'package:prvaapk/providers/auth_provider.dart';
import 'package:prvaapk/providers/category_provider.dart';
import 'package:prvaapk/providers/comment_provider.dart';
import 'package:prvaapk/providers/event_provider.dart';
import 'package:prvaapk/routes/app_router.dart';
import 'package:prvaapk/services/admin_service.dart';
import 'package:prvaapk/services/api_client.dart';
import 'package:prvaapk/services/auth_service.dart';
import 'package:prvaapk/services/category_service.dart';
import 'package:prvaapk/services/comment_service.dart';
import 'package:prvaapk/services/event_service.dart';
import 'package:prvaapk/services/geoapify_service.dart';
import 'package:prvaapk/services/token_storage_service.dart';
import 'package:prvaapk/services/weather_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GradEventApp());
}

/// Korenski widget aplikacije GradEvent sa Provider stanjem i GoRouter navigacijom.
class GradEventApp extends StatefulWidget {
  const GradEventApp({super.key});

  @override
  State<GradEventApp> createState() => _GradEventAppState();
}

class _GradEventAppState extends State<GradEventApp> {
  late final TokenStorageService _tokenStorage;
  late final ApiClient _apiClient;
  late final WeatherService _weatherService;
  late final GeoapifyService _geoapifyService;

  late final AuthProvider _authProvider;
  late final CategoryProvider _categoryProvider;
  late final EventProvider _eventProvider;
  late final CommentProvider _commentProvider;
  late final AdminProvider _adminProvider;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();

    _tokenStorage = TokenStorageService();
    _apiClient = ApiClient(tokenStorage: _tokenStorage);
    _weatherService = WeatherService();
    _geoapifyService = GeoapifyService();

    final authService = AuthService(
      apiClient: _apiClient,
      tokenStorage: _tokenStorage,
    );
    final categoryService = CategoryService(apiClient: _apiClient);
    final eventService = EventService(apiClient: _apiClient);
    final commentService = CommentService(apiClient: _apiClient);
    final adminService = AdminService(apiClient: _apiClient);

    _authProvider = AuthProvider(authService: authService)..init();
    _categoryProvider = CategoryProvider(categoryService: categoryService)
      ..loadCategories();
    _eventProvider = EventProvider(eventService: eventService)..loadEvents();
    _commentProvider = CommentProvider(commentService: commentService);
    _adminProvider = AdminProvider(
      adminService: adminService,
      commentService: commentService,
    );

    _appRouter = AppRouter(authProvider: _authProvider);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<WeatherService>.value(value: _weatherService),
        Provider<GeoapifyService>.value(value: _geoapifyService),
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider<CategoryProvider>.value(
          value: _categoryProvider,
        ),
        ChangeNotifierProvider<EventProvider>.value(value: _eventProvider),
        ChangeNotifierProvider<CommentProvider>.value(value: _commentProvider),
        ChangeNotifierProvider<AdminProvider>.value(value: _adminProvider),
      ],
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: _appRouter.router,
      ),
    );
  }
}
