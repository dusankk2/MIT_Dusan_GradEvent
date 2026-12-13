/// Opste konstante aplikacije i konfiguracioni parametri za KT2/KT3.
class AppConstants {
  AppConstants._();

  static const String appName = 'GradEvent';
  static const String appTagline = 'Svi lokalni dogadjaji na jednom mestu';
  static const String defaultCity = 'Novi Sad';

  /// Kada je `true`, servisni sloj koristi lokalne mock podatke (KT2 faza).
  /// U KT3 fazi postaviti na `false` ili proslediti `--dart-define=USE_MOCK_API=false`.
  static const bool useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: true,
  );

  /// Kljuc za OpenWeatherMap API (proslediti preko `--dart-define=OPENWEATHER_API_KEY=...`).
  static const String openWeatherApiKey = String.fromEnvironment(
    'OPENWEATHER_API_KEY',
    defaultValue: '',
  );

  /// Kljuc za Geoapify Autocomplete API (`--dart-define=GEOAPIFY_API_KEY=...`).
  static const String geoapifyApiKey = String.fromEnvironment(
    'GEOAPIFY_API_KEY',
    defaultValue: '',
  );

  static const Duration apiTimeout = Duration(seconds: 15);
  static const Duration searchDebounce = Duration(milliseconds: 400);

  /// Preset slike / baneri za brzo kreiranje dogadjaja u UI-ju.
  static const List<String> eventCoverPresets = [
    'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800',
    'https://images.unsplash.com/photo-1501281668745-f7f57925c3b4?w=800',
    'https://images.unsplash.com/photo-1517649763962-0c623066013b?w=800',
    'https://images.unsplash.com/photo-1523580494863-6f3031224c94?w=800',
  ];
}
