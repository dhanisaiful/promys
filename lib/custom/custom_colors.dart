import 'package:flutter/material.dart';

class CustomColors {
  CustomColors._();

  static const Color colorBackground = Color(0xFF111111);
  static const Color colorBackgroundButton = Color(0xFF1F1F23);
  static const Color colorBackgroundButtonOnboard = Color(0xFFA51EC7);
  static const Color colorBackgroundActivity = Color(0xFF111111);
  static const Color colorBackgroundTimer = Color(0xFFD8411D);
  static const Color colorBorderActivity = Color(0xFF1D283A);
  static const Color colorBackgroundDrawer = Color(0xFF222222);
  static const Color colorSubtitle = Color(0xFFAAAABB);
  static const Color colorPrimer = Color(0xFFFFFFFF);
  static const Color colorButton = Color(0xFFDBA900);
  static const Color colorBorder = Color(0xFFA0A0A0);
  static const Color colorSliderBackground = Color(0xFF303030);
  static const Color colorSliderIndicator = Color(0xFFFCBF22);
  static const Color colorSliderBoarding = Color(0xFF878787);
  static const Color colorTextWhite = Color(0xFFFFFFFF);

  static const Color colorBgSearchBar = Color(0xFF222222);
  static const Color colorBgCard = Color(0xFF222222);
  static const Color colorTextPrompt = Color(0xFF7E7D7D);
  static const Color colorBgTotalIndicator = Color(0xFF2B2B2B);

  static const gradientColor = LinearGradient(
    begin: Alignment.centerLeft, // Adjusted for angle
    end: Alignment.centerRight, // Adjusted for angle
    colors: [
      Color(0xFF5FB5EF),
      Color(0xFF76EAD8),
    ],
  );

  static const gradientPro = LinearGradient(
    begin: Alignment.centerLeft, // Adjusted for angle
    end: Alignment.centerRight, // Adjusted for angle
    colors: [
      Color(0xFF434343),
      Color(0xFF000000),
    ],
  );

  static const gradientOnboarding = LinearGradient(
    begin: Alignment.centerLeft, // Adjusted for angle
    end: Alignment.centerRight, // Adjusted for angle
    colors: [
      Color(0xFFB81C1C),
      Color(0xFF2443C3),
      Color(0xFFA51EC7),
    ],
  );
}