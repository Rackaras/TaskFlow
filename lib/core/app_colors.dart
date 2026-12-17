import 'package:flutter/material.dart';

/// Paleta de color propia de TaskFlow (tonos mates y pasteles).
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF5F6B8A); // Azul pizarra mate
  static const Color secondary = Color(0xFFB5CDBE); // Verde salvia pastel
  static const Color accent = Color(0xFFE8B4A0); // Durazno pastel
  static const Color card = Color(0xFFDCD6EC); // Lavanda pastel
  static const Color background = Color(0xFFF6F3EE); // Crema
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF3D4451);
  // Más oscuro que antes (0xFF7A8290) para llegar al contraste 4.5:1 de WCAG
  // AA sobre el fondo crema y la tarjeta lavanda.
  static const Color textSecondary = Color(0xFF4F5663);
}
