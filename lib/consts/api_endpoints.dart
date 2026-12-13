/// Centralizovane putanje ka Node.js / Express REST API-ju i spoljnim servisima.
class ApiEndpoints {
  ApiEndpoints._();

  /// Bazni URL Node.js + Express backend servera.
  /// Za Android emulator koristiti `http://10.0.2.2:5000/api`.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000/api',
  );

  // Autentifikacija i profil
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String me = '/auth/me';
  static const String updateProfile = '/users/profile';

  // Dogadjaji
  static const String events = '/events';
  static String eventById(String id) => '/events/$id';
  static String toggleAttend(String id) => '/events/$id/attend';

  // Kategorije
  static const String categories = '/categories';
  static String categoryById(String id) => '/categories/$id';

  // Komentari
  static String eventComments(String eventId) => '/events/$eventId/comments';
  static String commentById(String commentId) => '/comments/$commentId';

  // Admin rute
  static const String adminUsers = '/admin/users';
  static String adminToggleBlockUser(String userId) =>
      '/admin/users/$userId/block';
  static String adminDeleteUser(String userId) => '/admin/users/$userId';
  static const String adminComments = '/admin/comments';

  // Spoljni API servisi
  static const String openWeatherForecast =
      'https://api.openweathermap.org/data/2.5/forecast';
  static const String geoapifyAutocomplete =
      'https://api.geoapify.com/v1/geocode/autocomplete';
}
