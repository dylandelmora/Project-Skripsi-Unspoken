import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Warna utama dari Figma Unspoken Coffee
  static const Color primary = Color(0xFF3D52D5);       // Biru gelap toggle aktif
  static const Color primaryLight = Color(0xFF6B7FE8);  // Biru muda
  static const Color accent = Color(0xFF4FC3F7);        // Cyan border logo
  static const Color background = Color(0xFFF0F4FF);    // Background biru sangat muda
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color kalimatColor = Color(0xFF3D52D5);  // Warna label Kalimat-N
  static const Color resultBg = Color(0xFFFFFFFF);
  static const Color toggleBg = Color(0xFFFFFFFF);

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
          background: background,
          surface: surface,
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
        scaffoldBackgroundColor: background,
      );
}
