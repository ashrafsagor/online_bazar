import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Common Colors
  static const Color white = Colors.white;
  static const Color white70 = Colors.white70;
  static const Color white54 = Colors.white54;
  static const Color black = Colors.black;
  static const Color transparent = Colors.transparent;

  // Primary Branding Colors (Stitch Emerald Palette)
  static const Color primary = Color(0xFF059669); // Emerald-600
  static const Color primaryDark = Color(0xFF047857); // Emerald-700
  static const Color emerald800 = Color(0xFF065F46); // Emerald-800
  static const Color teal800 = Color(0xFF115E59); // Teal-800
  static const Color primaryLight = Color(0xFF2DD4BF); // Teal-400
  static const Color primaryAccent = Color(0xFF10B981); // Emerald-500
  static const Color primarySoftBg = Color(0xFFECFDF5); // Emerald-50
  static const Color primarySoftBorder = Color(0xFFD1FAE5); // Emerald-100

  // Splash Brand Colors
  static const Color splashTop = Color(0xFF22B07D);
  static const Color splashBottom = Color(0xFF0F5A43);

  // Secondary & Accents (Stitch Market Amber & Vendor Sky)
  static const Color amber400 = Color(0xFFFBBF24); // Amber-400
  static const Color secondary = Color(0xFFF59E0B); // Amber-500
  static const Color secondaryDark = Color(0xFFD97706); // Amber-600
  static const Color amber700 = Color(0xFFB45309); // Amber-700
  static const Color vendorSky50 = Color(0xFFF0F9FF); // Sky-50
  static const Color vendorSky100 = Color(0xFFE0F2FE); // Sky-100
  static const Color accent = Color(0xFF0284C7); // Sky-600
  static const Color vendorSky700 = Color(0xFF0369A1); // Sky-700
  static const Color rose500 = Color(0xFFF43F5E); // Rose-500 (Discount & Heart)

  // Stitch Slate Neutral Palette (Light)
  static const Color backgroundLight = Color(0xFFF8FAFC); // Slate-50
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color borderLight = Color(0xFFE2E8F0); // Slate-200
  static const Color textHintLight = Color(0xFF94A3B8); // Slate-400
  static const Color textSecondaryLight = Color(0xFF64748B); // Slate-500
  static const Color slate600 = Color(0xFF475569); // Slate-600
  static const Color textLabelLight = Color(0xFF334155); // Slate-700
  static const Color slate800 = Color(0xFF1E293B); // Slate-800
  static const Color textPrimaryLight = Color(0xFF0F172A); // Slate-900

  // Neutral Colors (Dark)
  static const Color backgroundDark = Color(0xFF090D16);
  static const Color surfaceDark = Color(0xFF131B2E);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color borderDark = Color(0xFF334155);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color successDark = Color(0xFF064E3B); // Emerald-900
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color rose600 = Color(0xFFE11D48);
  static const Color info = Color(0xFF3B82F6);
  static const Color rose50 = Color(0xFFFFF1F2);
  static const Color amber50 = Color(0xFFFFFBEB);
  static const Color purple50 = Color(0xFFFAF5FF);
  static const Color purple600 = Color(0xFF9333EA);

  // Payment Gateway Pill Colors
  static const Color bkashBg = Color(0xFFFCE7F3);
  static const Color bkashText = Color(0xFFBE185D);
  static const Color nagadBg = Color(0xFFFFEDD5);
  static const Color nagadText = Color(0xFF9A3412);
  static const Color rocketBg = Color(0xFFF3E8FF);
  static const Color rocketText = Color(0xFF7E22CE);
  static const Color visaBg = Color(0xFFDBEAFE);
  static const Color visaText = Color(0xFF1E40AF);

  // Google Brand Colors
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleGreen = Color(0xFF34A853);
  static const Color googleYellow = Color(0xFFFBBC05);
  static const Color googleRed = Color(0xFFEA4335);

  // Gradients
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      splashTop,
      splashBottom,
    ],
  );

  static const LinearGradient logoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      primaryLight,
      secondary,
    ],
  );

  static const LinearGradient promoBannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      emerald800,
      primaryDark,
      teal800,
    ],
  );
}
