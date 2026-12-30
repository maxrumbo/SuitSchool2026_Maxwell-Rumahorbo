import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get lightTheme {
    final poppinsFontFamily = GoogleFonts.poppins().fontFamily;
    final baseTextTheme = ThemeData.light(useMaterial3: true).textTheme.apply(
          fontFamily: poppinsFontFamily,
          bodyColor: AppColors.textDark,
          displayColor: AppColors.textDark,
        );

    return ThemeData(
      useMaterial3: true,
      fontFamily: poppinsFontFamily,
      scaffoldBackgroundColor: AppColors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.white,
        error: AppColors.error,
      ),
      textTheme: baseTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          height: 27 / 18,
          color: AppColors.textDark,
        ),
        iconTheme: const IconThemeData(
          color: AppColors.backIcon,
        ),
      ),
    );
  }
}
