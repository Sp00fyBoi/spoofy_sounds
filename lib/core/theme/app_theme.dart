import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_sizes.dart';

/// This class will handle the whole application theme
class AppTheme {

  static const TextStyle defaultStyle = TextStyle();

  static const Color darkPrimaryColor = Color(0xFF431A00); // Dark Brownish (#431a00)
  static const Color primaryColor = Color(0xFFFE3D01); // Bright Red-Orange (#fe3d01)
  static const Color secondaryColor = Color(0xFFAE1400); // Dark Red (#ae1400)
  static const Color tertiaryColor = Color(0xFFD92700); // Middle Dark Red (#d92700)

  static Color unSelectedTextColor = Colors.grey[400] ?? Colors.grey; // Lighter grey for contrast
  static Color lightTextColor = Colors.grey[900] ?? Colors.grey; // Darker grey
  static const Color textColor = Colors.black; // Keep black
  static const Color colorSchemeTextColor = Colors.white; // White for contrast
  static Color scaffoldBgColor = Colors.grey[100] ?? Colors.grey; // Lighter background

  static const Color borderColor = Color(0xFFD92700); // Middle Red
  static const Color textFieldBorderColor = Color(0xFFAE1400); // Dark Red - same as secondary below
  static const Color whiteColor = Colors.white; // White stays white
  static const Color blackColor = Colors.black; // Black stays black
  static const Color redColor = Color(0xFFFE3D01); // Use bright red-orange

  static Color disabledColor = Colors.red[200] ?? Colors.red; // Lighter red for disabled state


  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: whiteColor,
    primaryColor: primaryColor,
    textTheme: GoogleFonts.outfitTextTheme(),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(primaryColor.withAlpha(10)),
        side: WidgetStatePropertyAll(
          BorderSide(
            color: primaryColor.withAlpha(100),
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              AppSize.radiusM,
            ),
          ),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSize.radiusM),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: primaryColor, width: 1.0),
        borderRadius: BorderRadius.circular(AppSize.radiusM),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: primaryColor, width: 1.0),
        borderRadius: BorderRadius.circular(AppSize.radiusM),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.red, width: 1.0),
        borderRadius: BorderRadius.circular(AppSize.radiusM),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.only(top: 12.0, bottom: 12.0, left: 16.0, right: 16.0),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: const WidgetStatePropertyAll(
          AppTheme.primaryColor,
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              AppSize.radiusM,
            ),
          ),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSize.radiusM),
          ),
        ),
        backgroundColor: const WidgetStatePropertyAll(
          AppTheme.primaryColor,
        ),
        foregroundColor: const WidgetStatePropertyAll(
          AppTheme.colorSchemeTextColor,
        ),
        textStyle: WidgetStatePropertyAll(
          defaultStyle.copyWith(
            color: AppTheme.colorSchemeTextColor,
            fontSize: 16.00,
          ),
        ),
      ),
    ),
    colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
    useMaterial3: true,
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.all(AppTheme.primaryColor),
    ),
  );
}