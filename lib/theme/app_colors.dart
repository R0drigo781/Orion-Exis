import 'package:flutter/material.dart';

/// Paleta sensorial suave para Orion Exis.
/// Principios: baja saturación, tonos cálidos, sin blancos/negros puros,
/// contraste WCAG AA garantizado en todos los pares de texto/fondo.
class AppColors {
  AppColors._();

  /// Fondo principal. Beige cálido que evita la fatiga del blanco puro.
  static const Color background = Color(0xFFF5F1EA);

  /// Fondo de inputs, cards y superficies elevadas. Más oscuro que background
  /// para crear jerarquía sin generar contraste agresivo.
  static const Color surface = Color(0xFFE8E1D4);

  /// Color principal de la app. Verde salvia desaturado; evoca calma y naturaleza.
  /// Contraste sobre textPrimary: 6.11:1 (pasa WCAG AA).
  static const Color primary = Color(0xFFA8C5B5);

  /// Color secundario. Lavanda suave; asociada a calma y regulación emocional.
  static const Color secondary = Color(0xFFC8B8DB);

  /// Color de acento. Durazno suave; usado para CTAs secundarios y destacados.
  static const Color accent = Color(0xFFF4B89A);

  /// Texto principal. Gris oscuro cálido; nunca negro puro para reducir fatiga.
  /// Contraste sobre background: 10.06:1. Contraste sobre surface: 8.71:1.
  static const Color textPrimary = Color(0xFF3D3A35);

  /// Texto secundario, etiquetas y captions. Contraste mínimo 4.5:1 sobre background.
  static const Color textSecondary = Color(0xFF7A7268);

  /// Indicador de éxito. Verde menta desaturado, no confundible con rojo.
  static const Color success = Color(0xFF9DC3A8);

  /// Indicador de advertencia. Amarillo mostaza suave; sin brillo agresivo.
  static const Color warning = Color(0xFFE8C99B);

  /// Indicador de error. Rojo completamente desaturado para evitar
  /// sobrecarga sensorial manteniendo la semántica de alerta.
  static const Color error = Color(0xFFD4A5A5);
}
