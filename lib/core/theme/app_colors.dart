import 'package:flutter/material.dart';

/// Все цвета приложения "Yoldayım".
/// Bosphorus Blue palette — вдохновлено водами Босфора.
class AppColors {
  AppColors._(); // приватный конструктор — нельзя создать объект

  // === Главные (Bosphorus Blue) ===
  static const Color primary = Color(0xFF0A4D8C);       // глубокий синий Босфор
  static const Color primaryLight = Color(0xFF2E7BB8);  // светлее (для градиентов)
  static const Color primaryDark = Color(0xFF063361);   // темнее (для теней)

  // === Акценты ===
  static const Color accent = Color(0xFFFF7A45);        // оранжевый закат İstanbul
  static const Color success = Color(0xFF00B894);       // автобус идёт по расписанию
  static const Color warning = Color(0xFFFFC048);       // автобус опаздывает
  static const Color error = Color(0xFFEE5253);         // рейс отменён

  // === Фоны ===
  static const Color background = Color(0xFFF7F9FC);    // главный фон
  static const Color surface = Color(0xFFFFFFFF);       // карточки
  static const Color surfaceAlt = Color(0xFFEEF2F7);    // вторичный фон

  // === Текст ===
  static const Color textPrimary = Color(0xFF1A2332);   // черный, не #000
  static const Color textSecondary = Color(0xFF6B7280); // серый
  static const Color textTertiary = Color(0xFF9CA3AF);  // светло-серый
  static const Color textOnPrimary = Color(0xFFFFFFFF); // белый текст на синем

  // === Бордеры и разделители ===
  static const Color border = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFEEEEEE);
}
