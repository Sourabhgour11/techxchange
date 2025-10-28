import 'dart:io';
import 'package:flutter/material.dart';
import 'package:TechXChange/app/utilities/app_colors.dart';

class AppConstants {
  static const gradientColors = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.primaryColor,
      AppColors.whiteColor,
      AppColors.redColor, // Primary blue tint
    ],
    stops: [0.0, 0.5, 1.0],
  );
  static const gradientbottomBarColors = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.primaryColor,
      AppColors.whiteColor, // Primary blue tint
    ],
    stops: [0.0, 1.0],
  );

  static final String deviceType = Platform.isAndroid ? 'android' : 'ios';
  static String playerId = '';
  static String deviceId = '';
  static const String oneSignalId = "2f54ce14-849b-4200-9eab-c912f93080d2";
  static int isSubscribed = 0;

  // Login status
  static bool isLoggedIn = false;

  static const String currency = 'AED ';

  // App settings
  static bool isFirstLaunch = true;
  static String currentLanguage = 'en';

  static bool get isUserLoggedIn => isLoggedIn;
}
