import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Modern Neutral Theme with Service-Specific Colors
  static const Color primaryAccent = Color(0xFF6366F1); // Indigo - main accent
  static const Color backgroundPrimary = Color(0xFFFAFAFC);
  static const Color backgroundSecondary = Color(0xFFF8FAFC);
  static const Color cardWhite = Color(0xFFFFFFFF);
  
  // Service-specific colors
  static const Color electricalColor = Color(0xFFF59E0B); // Amber
  static const Color plumbingColor = Color(0xFF3B82F6); // Blue
  static const Color gardeningColor = Color(0xFF10B981); // Emerald
  static const Color cleaningColor = Color(0xFF8B5CF6); // Violet
  static const Color mechanicColor = Color(0xFFEF4444); // Red
  static const Color carpentryColor = Color(0xFF92400E); // Brown
  static const Color paintingColor = Color(0xFFEC4899); // Pink
  static const Color acColor = Color(0xFF06B6D4); // Cyan for AC/HVAC
  static const Color securityColor = Color(0xFF7C3AED); // Purple for Security
  static const Color movingColor = Color(0xFFF97316); // Orange for Moving
  static const Color petCareColor = Color(0xFF84CC16); // Lime for Pet Care
  static const Color tutorColor = Color(0xFF0EA5E9); // Sky blue for Tutoring
  
  // Status colors
  static const Color successColor = Color(0xFF22C55E); // Green
  static const Color warningColor = Color(0xFFF59E0B); // Amber
  static const Color errorColor = Color(0xFFEF4444); // Red
  static const Color infoColor = Color(0xFF3B82F6); // Blue
  
  // Neutral colors - Ultra modern and clean
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textLight = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFFCBD5E1);
  static const Color softGray = Color(0xFFF1F5F9); // Added missing softGray
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderMedium = Color(0xFFCBD5E1);
  static const Color surfaceLight = Color(0xFFF1F5F9);
  static const Color surfaceMedium = Color(0xFFE2E8F0);
  
  // Gradient colors
  static const Color gradientStart = Color(0xFF6366F1);
  static const Color gradientEnd = Color(0xFF8B5CF6);
  
  // Glassmorphism colors
  static const Color glassWhite = Color(0x40FFFFFF);
  static const Color glassBorder = Color(0x30FFFFFF);

  // Helper method to get service-specific colors
  static Color getServiceColor(String service) {
    switch (service.toLowerCase()) {
      case 'electrical':
      case 'electrician':
        return electricalColor;
      case 'plumbing':
      case 'plumber':
        return plumbingColor;
      case 'gardening':
      case 'gardener':
        return gardeningColor;
      case 'cleaning':
      case 'cleaner':
        return cleaningColor;
      case 'mechanic':
      case 'automotive':
        return mechanicColor;
      case 'carpentry':
      case 'carpenter':
        return carpentryColor;
      case 'painting':
      case 'painter':
        return paintingColor;
      case 'ac':
      case 'hvac':
      case 'air conditioning':
        return acColor;
      case 'security':
      case 'guard':
        return securityColor;
      case 'moving':
      case 'relocation':
        return movingColor;
      case 'pet care':
      case 'pet':
        return petCareColor;
      case 'tutor':
      case 'tutoring':
      case 'education':
        return tutorColor;
      default:
        return primaryAccent;
    }
  }

  // Helper method to get lighter version of service color
  static Color getServiceColorLight(String service) {
    return getServiceColor(service).withValues(alpha: 0.1);
  }

  // Helper method to get medium version of service color
  static Color getServiceColorMedium(String service) {
    return getServiceColor(service).withValues(alpha: 0.2);
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: GoogleFonts.poppins().fontFamily,
      scaffoldBackgroundColor: backgroundPrimary,
      colorScheme: const ColorScheme.light(
        primary: primaryAccent,
        secondary: electricalColor,
        surface: cardWhite,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        iconTheme: const IconThemeData(color: textPrimary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryAccent,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: primaryAccent.withValues(alpha: 0.3),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.poppins(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          height: 1.2,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          height: 1.3,
          letterSpacing: -0.3,
        ),
        headlineSmall: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          height: 1.3,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textPrimary,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textSecondary,
          height: 1.5,
        ),
        bodySmall: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: textLight,
          height: 1.4,
        ),
      ),
    );
  }
}