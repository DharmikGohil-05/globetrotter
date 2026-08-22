import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppStyles {
  // Border Radii (Refined, minimal, non-cartoonish)
  static const BorderRadius radiusSm = BorderRadius.all(Radius.circular(8));
  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(12));
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(16));
  static const BorderRadius radiusXl = BorderRadius.all(Radius.circular(24));
  
  // Shadows (Very soft, subtle depth)
  static final List<BoxShadow> shadowSoft = [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> shadowMedium = [
    BoxShadow(
      color: AppColors.deepCharcoal.withOpacity(0.06),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  // Subtle Translucent Styling (Glass elements)
  static BoxDecoration glassOverlay = BoxDecoration(
    color: AppColors.softWhite.withOpacity(0.75),
    borderRadius: radiusMd,
    border: Border.all(
      color: AppColors.softWhite.withOpacity(0.3),
      width: 1.5,
    ),
  );

  static BoxDecoration glassCard = BoxDecoration(
    color: AppColors.softWhite.withOpacity(0.85),
    borderRadius: radiusLg,
    border: Border.all(
      color: AppColors.softWhite.withOpacity(0.4),
      width: 1.0,
    ),
    boxShadow: shadowSoft,
  );

  // Typography - Serif (Playfair Display for editorial feel)
  static TextStyle titleSerif({
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.deepForest,
    double? height,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  // Typography - Sans-serif (Outfit for clean modern interface)
  static TextStyle bodySans({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.normal,
    Color color = AppColors.deepCharcoal,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.outfit(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }
}
