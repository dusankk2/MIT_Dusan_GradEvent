/// Nazivi i putanje ruta za go_router navigaciju.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String myEvents = '/my-events';
  static const String createEvent = '/events/create';
  static const String profile = '/profile';
  static const String admin = '/admin';

  static String eventDetails(String id) => '/events/$id';
  static String editEvent(String id) => '/events/$id/edit';
}
