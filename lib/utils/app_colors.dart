import 'package:flutter/material.dart';

class AppColors {
  // Modern Color Palette - Deeper Blues and Better Contrasts
  static const Color primaryBlue = Color(0xFF1565C0); // Deeper blue for sophistication
  static const Color secondaryBlue = Color(0xFF42A5F5); // Kept for consistency
  static const Color accentBlue = Color(0xFF0277BD); // New accent color

  // Enhanced Gradients for Modern Look
  static const Gradient blueGradient = LinearGradient(
    colors: [
      Color(0xFFE8F5E8), // Very light green-blue tint
      Color(0xFFE3F2FD), // Light blue
      Color(0xFFBBDEFB), // Medium blue
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.5, 1.0],
  );

  static const Gradient primaryGradient = LinearGradient(
    colors: [
      Color(0xFF1565C0), // Deep blue
      Color(0xFF1976D2), // Medium blue
      Color(0xFF42A5F5), // Light blue
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Modern M3 Roles with Enhanced Contrast
  static const Color primary = primaryBlue;
  static const Color onPrimary = Colors.white;
  static const Color primaryContainer = Color(0xFF90CAF9);
  static const Color onPrimaryContainer = Color(0xFF0D47A1);

  static const Color secondary = Color(0xFF64B5F6);
  static const Color onSecondary = Colors.white;
  static const Color secondaryContainer = Color(0xFFE3F2FD);
  static const Color onSecondaryContainer = Color(0xFF1565C0);

  // Refined Surface Colors for Better Depth
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF0D1117); // Near black for better contrast
  static const Color surfaceVariant = Color(0xFFF8FAFC); // Slightly warmer gray
  static const Color onSurfaceVariant = Color(0xFF586069); // Better gray

  static const Color background = Color(0xFFF6F8FA); // Warmer background
  static const Color onBackground = onSurface;

  static const Color error = Color(0xFFDA3633); // Modern red
  static const Color onError = Colors.white;

  // Enhanced Utilities
  static const Color textPrimary = onSurface;
  static const Color textSecondary = onSurfaceVariant;
  static const Color textHint = Color(0xFF8B949E);
  static const Color divider = Color(0xFFD1D9E0);
  static const Color cardShadow = Color(0x1F000000); // Subtle shadow

  // New Modern Colors
  static const Color success = Color(0xFF238636);
  static const Color warning = Color(0xFFD29922);
  static const Color info = Color(0xFF79C0FF);
}
