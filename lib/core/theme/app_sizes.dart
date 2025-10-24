import 'package:flutter/cupertino.dart';
import 'package:gap/gap.dart';

class AppSize {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;

  static void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
  }

  /// Constants
  static const double displayLarge = 112.0;
  static const double displayMedium = 56.0;
  static const double displaySmall = 45.0;

  static const double headlineLarge = 40.0;
  static const double headlineMedium = 34.0;
  static const double headlineSmall = 24.0;

  static const double titleLarge = 22.0;
  static const double titleMedium = 16.0;
  static const double titleSmall = 14.0;

  static const double bodyLarge = 16.0;
  static const double bodyMedium = 14.0;
  static const double bodySmall = 12.0;

  static const double labelLarge = 14.0;
  static const double labelMedium = 12.0;
  static const double labelSmall = 11.0;

  static const Duration tooFastDuration = Duration(milliseconds: 100);
  static const Duration fastDuration = Duration(milliseconds: 250);
  static const Duration defaultDuration = Duration(milliseconds: 350);
  static const Duration slowDuration = Duration(milliseconds: 450);
  static const Duration tooSlowDuration = Duration(milliseconds: 650);

  static const double extraSmallPadding = 4.0;
  static const double smallPadding = 8.0;
  static const double defaultPadding = 16.0;
  static const double mediumPadding = 24.0;
  static const double largePadding = 32.0;
  static const double extraLargePadding = 40.0;

  static const Gap gapXXS = Gap(4);
  static const Gap gapXS = Gap(6);
  static const Gap gapSM = Gap(12);
  static const Gap gapM = Gap(16);
  static const Gap gapLM = Gap(24);
  static const Gap gapL = Gap(32);
  static const Gap gapXL = Gap(48);
  static const Gap gapXXL = Gap(54);

  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusXXL = 30.0;
}