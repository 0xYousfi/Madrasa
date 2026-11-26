import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Couleurs de la maquette « jardin lumineux ».
class AppColors {
  static const ground = Color(0xFFF4F8F3);
  static const ink = Color(0xFF1D2B24);
  static const muted = Color(0xFF4A5A52);
  static const green = Color(0xFF1F6F4A);
  static const line = Color(0xFFD5E2D9);
  static const sun = Color(0xFFF5A524);
  static const sunBg = Color(0xFFFFF1D6);
  static const sunLine = Color(0xFFF3D08F);
  static const sunInk = Color(0xFF8A4B00);
  static const sunText = Color(0xFF3A2200);
  static const goodBg = Color(0xFFE3F4E8);
  static const teal = Color(0xFF0F6B63);
  static const tealBg = Color(0xFFEEF7F6);
  static const tealLine = Color(0xFFCBE3E0);
}

/// Titres : police arrondie qui gère aussi l'arabe.
TextStyle titleStyle(double size, {Color color = AppColors.ink}) {
  return GoogleFonts.getFont(
    'Baloo Bhaijaan 2',
    fontSize: size,
    fontWeight: FontWeight.w800,
    color: color,
    height: 1.15,
  );
}

/// Texte courant.
TextStyle bodyStyle(double size,
    {FontWeight weight = FontWeight.w700, Color color = AppColors.ink, double height = 1.35}) {
  return GoogleFonts.getFont(
    'Nunito',
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.green),
    scaffoldBackgroundColor: AppColors.ground,
  );
  return base.copyWith(
    textTheme: GoogleFonts.nunitoTextTheme(base.textTheme).apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
  );
}
