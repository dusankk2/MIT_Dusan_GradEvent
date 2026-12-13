import 'package:flutter/material.dart';

/// Centralna paleta boja aplikacije GradEvent.
class AppColors {
  AppColors._();

  // Primarne brend boje
  static const Color primary = Color(0xFF1E3A8A); // Duboka gradska plava
  static const Color primaryLight = Color(0xFF3B82F6);
  static const Color primaryDark = Color(0xFF172554);

  // Sekundarna i akcentna boja
  static const Color secondary = Color(0xFFF97316); // Topla narandzasta za akcije
  static const Color secondaryLight = Color(0xFFFFEDD5);
  static const Color accent = Color(0xFF0D9488); // Tirkizna za potvrde ("Idem")

  // Pozadine i povrsine
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFE2E8F0);

  // Tekst
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  // Statusne boje
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0284C7);

  // Vremenska prognoza
  static const Color weatherGradientStart = Color(0xFF0EA5E9);
  static const Color weatherGradientEnd = Color(0xFF1D4ED8);

  // Uloge
  static const Color guestBadge = Color(0xFF64748B);
  static const Color userBadge = Color(0xFF2563EB);
  static const Color adminBadge = Color(0xFF9333EA);

  /// Parsira hex string (npr. "#FF5733") u [Color] sa sigurnim fallback-om.
  static Color fromHex(String? hex, {Color fallback = primaryLight}) {
    if (hex == null || hex.trim().isEmpty) return fallback;
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final parsed = int.tryParse('FF$cleaned', radix: 16);
      if (parsed != null) return Color(parsed);
    } else if (cleaned.length == 8) {
      final parsed = int.tryParse(cleaned, radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return fallback;
  }
}
