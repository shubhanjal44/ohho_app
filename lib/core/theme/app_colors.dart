import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors - Metallic Black & Dark Charcoal
  static const Color primaryBlack = Color(0xFF0A0E27);
  static const Color darkCharcoal = Color(0xFF1A1F3A);
  static const Color metallic = Color(0xFF2D3142);

  // Accent Colors - Neon Orange & Electric Yellow
  static const Color neonOrange = Color(0xFFFF6B35);
  static const Color brightOrange = Color(0xFFFF8C42);
  static const Color electricYellow = Color(0xFFFFD60A);
  static const Color softYellow = Color(0xFFFFA500);

  // Supporting Colors
  static const Color neonPurple = Color(0xFFB537F2);
  static const Color neonCyan = Color(0xFF00D9FF);
  static const Color neonPink = Color(0xFFFF006E);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGrey = Color(0xFFE8E8E8);
  static const Color mediumGrey = Color(0xFF8C92AC);
  static const Color darkGrey = Color(0xFF4A4E69);
  static const Color veryDarkGrey = Color(0xFF2A2D42);

  // Status Colors
  static const Color successGreen = Color(0xFF00D084);
  static const Color errorRed = Color(0xFFFF3860);
  static const Color warningOrange = Color(0xFFFFC107);
  static const Color infoBlue = Color(0xFF3B82F6);

  // Gradient Colors
  static const Gradient neonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [neonOrange, brightOrange],
  );

  static const Gradient purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [neonPurple, neonPink],
  );

  static const Gradient cyberpunkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [neonOrange, electricYellow, neonPink],
    stops: [0.0, 0.5, 1.0],
  );

  // Glassmorphism colors with transparency
  static const Color glassLight = Color.fromRGBO(255, 255, 255, 0.1);
  static const Color glassDark = Color.fromRGBO(0, 0, 0, 0.2);

  // Shadow colors for depth
  static const Color shadowColor = Color.fromRGBO(0, 0, 0, 0.3);
}
