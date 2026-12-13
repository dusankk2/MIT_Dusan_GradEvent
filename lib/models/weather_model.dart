/// Model vremenske prognoze za dan odrzavanja dogadjaja (OpenWeatherMap).
class WeatherForecast {
  const WeatherForecast({
    required this.temperatureCelsius,
    required this.feelsLikeCelsius,
    required this.description,
    required this.conditionMain,
    required this.humidity,
    required this.windSpeedMs,
    required this.forecastFor,
    this.isMock = false,
  });

  final double temperatureCelsius;
  final double feelsLikeCelsius;
  final String description;
  final String conditionMain; // Clear, Clouds, Rain, Snow, Thunderstorm
  final int humidity;
  final double windSpeedMs;
  final DateTime forecastFor;
  final bool isMock;

  bool get isRainy =>
      conditionMain.toLowerCase().contains('rain') ||
      conditionMain.toLowerCase().contains('thunderstorm') ||
      conditionMain.toLowerCase().contains('drizzle');

  /// Preporuka posetiocu na osnovu prognoze.
  String get visitorAdvice {
    if (isRainy) {
      return 'Moguce padavine — ponesite kisobran ili proverite zatvoreni prostor.';
    }
    if (temperatureCelsius < 8) {
      return 'Hladnije vreme — preporucujemo topliju garderobu.';
    }
    if (temperatureCelsius > 27) {
      return 'Veoma toplo — ponesite vodu i laganu odecu.';
    }
    return 'Prijatni vremenski uslovi za posetu dogadjaju.';
  }

  /// Parsiranje pojedinacne stavke iz OpenWeatherMap `/forecast` JSON odgovora.
  factory WeatherForecast.fromOpenWeatherJson(Map<String, dynamic> json) {
    final main = (json['main'] as Map<String, dynamic>?) ?? {};
    final weatherList = (json['weather'] as List?) ?? [];
    final weather = weatherList.isNotEmpty
        ? (weatherList.first as Map<String, dynamic>)
        : <String, dynamic>{};
    final wind = (json['wind'] as Map<String, dynamic>?) ?? {};
    final dtSeconds = (json['dt'] as num?)?.toInt();

    return WeatherForecast(
      temperatureCelsius: (main['temp'] as num?)?.toDouble() ?? 18.0,
      feelsLikeCelsius: (main['feels_like'] as num?)?.toDouble() ?? 17.5,
      description: (weather['description'] ?? 'vedro').toString(),
      conditionMain: (weather['main'] ?? 'Clear').toString(),
      humidity: (main['humidity'] as num?)?.toInt() ?? 55,
      windSpeedMs: (wind['speed'] as num?)?.toDouble() ?? 2.5,
      forecastFor: dtSeconds != null
          ? DateTime.fromMillisecondsSinceEpoch(dtSeconds * 1000)
          : DateTime.now(),
      isMock: false,
    );
  }
}
