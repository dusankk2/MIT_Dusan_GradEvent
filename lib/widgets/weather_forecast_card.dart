import 'package:flutter/material.dart';
import 'package:prvaapk/consts/app_colors.dart';
import 'package:prvaapk/models/weather_model.dart';
import 'package:prvaapk/utils/date_formatter.dart';

/// Kartica vremenske prognoze za ekran detalja dogadjaja (OpenWeatherMap).
class WeatherForecastCard extends StatelessWidget {
  const WeatherForecastCard({
    super.key,
    required this.forecast,
    this.isLoading = false,
    this.isOutdoor = true,
  });

  final WeatherForecast? forecast;
  final bool isLoading;
  final bool isOutdoor;

  IconData _weatherIcon(String condition) {
    final lower = condition.toLowerCase();
    if (lower.contains('rain') || lower.contains('drizzle')) {
      return Icons.umbrella_rounded;
    }
    if (lower.contains('thunder')) return Icons.thunderstorm_rounded;
    if (lower.contains('snow')) return Icons.ac_unit_rounded;
    if (lower.contains('cloud')) return Icons.cloud_rounded;
    return Icons.wb_sunny_rounded;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text('Ucitavanje vremenske prognoze...'),
          ],
        ),
      );
    }

    final data = forecast;
    if (data == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.weatherGradientStart,
            AppColors.weatherGradientEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _weatherIcon(data.conditionMain),
                color: Colors.white,
                size: 36,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Prognoza za ${DateFormatter.formatDate(data.forecastFor)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${data.temperatureCelsius.round()}°C • ${data.description}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isOutdoor ? 'Na otvorenom' : 'U zatvorenom',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _statChip(
                Icons.thermostat_outlined,
                'Osecaj ${data.feelsLikeCelsius.round()}°C',
              ),
              const SizedBox(width: 12),
              _statChip(Icons.water_drop_outlined, '${data.humidity}% vlaz.'),
              const SizedBox(width: 12),
              _statChip(
                Icons.air_rounded,
                '${data.windSpeedMs.toStringAsFixed(1)} m/s',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              data.visitorAdvice,
              style: const TextStyle(
                fontSize: 12.5,
                color: Colors.white,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.9)),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.92),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
