import 'package:flutter/material.dart';

/// CountryDrive Brand Color Tokens
/// Ported directly from CountryDrive Web Design System
class AppColors {
  // Primary Orange Palette
  static const Color primaryOrange = Color(0xFFFF7900);
  static const Color orangeHover = Color(0xFFE86B00);
  static const Color softOrange = Color(0xFFFFF3E8);
  static const Color orangeLight = Color(0xFFFFE0B2);

  // Dark Navy & Slate Headings
  static const Color darkNavy = Color(0xFF102A43);
  static const Color navyLight = Color(0xFF243B53);
  static const Color slate = Color(0xFF334E68);

  // Neutral Background & Surface Canvas
  static const Color background = Color(0xFFF7F9FC);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderMedium = Color(0xFFCBD5E1);

  // Semantic & Feedback Colors
  static const Color successGreen = Color(0xFF059669);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color trustBlue = Color(0xFF2563EB);
  static const Color trustBlueLight = Color(0xFFDBEAFE);
  static const Color warningAmber = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color errorRed = Color(0xFFDC2626);
  static const Color errorLight = Color(0xFFFEE2E2);

  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  // Gradients
  static const LinearGradient orangeGradient = LinearGradient(
    colors: [Color(0xFFFF7900), Color(0xFFFF9233)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient navyGradient = LinearGradient(
    colors: [Color(0xFF102A43), Color(0xFF1E3A5F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient hostCardGradient = LinearGradient(
    colors: [Color(0xFF102A43), Color(0xFF1B3754)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
