import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:prvaapk/consts/api_endpoints.dart';
import 'package:prvaapk/consts/app_constants.dart';
import 'package:prvaapk/models/weather_model.dart';

/// Servis za preuzimanje vremenske prognoze za dan dogadjaja (OpenWeatherMap).
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<WeatherForecast> getForecastForEvent({
    required double latitude,
    required double longitude,
    required DateTime eventDate,
  }) async {
    if (AppConstants.openWeatherApiKey.isNotEmpty) {
      try {
        final uri = Uri.parse(ApiEndpoints.openWeatherForecast).replace(
          queryParameters: {
            'lat': latitude.toString(),
            'lon': longitude.toString(),
            'appid': AppConstants.openWeatherApiKey,
            'units': 'metric',
            'lang': 'sr',
          },
        );
        final response = await _client.get(uri).timeout(AppConstants.apiTimeout);
        if (response.statusCode == 200) {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          final list = (json['list'] as List?) ?? [];
          if (list.isNotEmpty) {
            final targetMs = eventDate.millisecondsSinceEpoch;
            Map<String, dynamic> closest = list.first as Map<String, dynamic>;
            int minDiff = 1 << 60;
            for (final raw in list) {
              final item = raw as Map<String, dynamic>;
              final dtMs = ((item['dt'] as num?)?.toInt() ?? 0) * 1000;
              final diff = (dtMs - targetMs).abs();
              if (diff < minDiff) {
                minDiff = diff;
                closest = item;
              }
            }
            return WeatherForecast.fromOpenWeatherJson(closest);
          }
        }
      } catch (_) {
        // Fallback na lokalnu simulaciju prognoze ako spoljni API nije dostupan.
      }
    }

    return _buildFallbackForecast(eventDate);
  }

  WeatherForecast _buildFallbackForecast(DateTime eventDate) {
    final seed = eventDate.day + eventDate.month;
    final options = [
      WeatherForecast(
        temperatureCelsius: 14.0,
        feelsLikeCelsius: 13.0,
        description: 'Pretezno vedro',
        conditionMain: 'Clear',
        humidity: 52,
        windSpeedMs: 2.4,
        forecastFor: eventDate,
        isMock: true,
      ),
      WeatherForecast(
        temperatureCelsius: 11.5,
        feelsLikeCelsius: 10.0,
        description: 'Umereno oblacno',
        conditionMain: 'Clouds',
        humidity: 64,
        windSpeedMs: 3.6,
        forecastFor: eventDate,
        isMock: true,
      ),
      WeatherForecast(
        temperatureCelsius: 9.0,
        feelsLikeCelsius: 7.5,
        description: 'Slaba kisa',
        conditionMain: 'Rain',
        humidity: 81,
        windSpeedMs: 4.2,
        forecastFor: eventDate,
        isMock: true,
      ),
    ];
    return options[seed % options.length];
  }
}
