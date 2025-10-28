import 'package:flutter/material.dart';

class AppColors {
  // ===== PRIMARY BRAND COLORS =====
  // Main brand color - Deep Purple
  static const Color primaryColor = Color(0xFF6B46C1);
  static const Color primaryDark = Color(0xFF553C9A);
  static const Color primaryLight = Color(0xFF9F7AEA);

  // Secondary brand color - Bright Blue
  static const Color secondaryColor = Color(0xFF3B82F6);
  static const Color secondaryDark = Color(0xFF2563EB);
  static const Color secondaryLight = Color(0xFF60A5FA);

  // Accent color - Purple Gradient
  static const Color accentColor = Color(0xFF8B5CF6);
  static const Color accentDark = Color(0xFF7C3AED);
  static const Color accentLight = Color(0xFFA78BFA);

  // ===== NEUTRAL COLORS =====
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color blackColor = Color(0xFF000000);
  static const Color backgroundColor = Color(
    0xFFF8F7FF,
  ); // Light purple background
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color cardColor = Color(0xFFFFFFFF);

  // Purple theme specific colors
  static const Color purpleBackground = Color(
    0xFF6B46C1,
  ); // Deep purple for featured sections
  static const Color purpleCard = Color(0xFF4C1D95); // Dark purple for cards
  static const Color purpleLight = Color(0xFFEDE9FE); // Very light purple
  static const Color purpleBorder = Color(0xFFE879F9); // Pink-purple border

  // Grey scale
  static const Color grey50 = Color(0xFFF9FAFB);
  static const Color grey100 = Color(0xFFF3F4F6);
  static const Color grey200 = Color(0xFFE5E7EB);
  static const Color grey300 = Color(0xFFD1D5DB);
  static const Color grey400 = Color(0xFF9CA3AF);
  static const Color grey500 = Color(0xFF6B7280);
  static const Color grey600 = Color(0xFF4B5563);
  static const Color grey700 = Color(0xFF374151);
  static const Color grey800 = Color(0xFF1F2937);
  static const Color grey900 = Color(0xFF111827);

  // Legacy grey colors (for backward compatibility)
  static const Color greyColor = grey500;
  static const Color lightGreyColor = grey300;
  static const Color darkGreyColor = grey700;

  // ===== TEXT COLORS =====
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textDisabled = Color(0xFFD1D5DB);

  // Legacy text colors
  static const Color textColor = textPrimary;
  static const Color textSecondaryColor = textSecondary;

  // ===== STATUS COLORS =====
  static const Color successColor = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color successDark = Color(0xFF059669);

  static const Color errorColor = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color errorDark = Color(0xFFDC2626);

  static const Color warningColor = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color warningDark = Color(0xFFD97706);

  static const Color infoColor = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFDBEAFE);
  static const Color infoDark = Color(0xFF2563EB);

  // ===== UI ELEMENT COLORS =====
  static const Color borderColor = Color(0xFFE5E7EB);
  static const Color borderLight = Color(0xFFF3F4F6);
  static const Color borderDark = Color(0xFFD1D5DB);

  static const Color iconColor = Color(0xFF6B7280);
  static const Color iconActive = primaryColor;
  static const Color iconInactive = Color(0xFF9CA3AF);

  // Shadow colors
  static const Color shadowColor = Color(0x1A000000);
  static const Color shadowLight = Color(0x0A000000);
  static const Color shadowDark = Color(0x33000000);

  // ===== LEGACY COLORS (for backward compatibility) =====
  static const Color redColor = errorColor;
  static const Color greenColor = successColor;
  static const Color blueColor = primaryColor;
  static const Color yellowColor = warningColor;
  static const Color orangeColor = Color.fromARGB(255, 241, 175, 50);

  // ===== GRADIENT COLORS =====
  static const List<Color> primaryGradient = [
    Color(0xFF6B46C1),
    Color(0xFF553C9A),
  ];

  static const List<Color> secondaryGradient = [
    Color(0xFF3B82F6),
    Color(0xFF2563EB),
  ];

  static const List<Color> accentGradient = [
    Color(0xFF8B5CF6),
    Color(0xFF7C3AED),
  ];

  // Purple theme gradients
  static const List<Color> purpleGradient = [
    Color(0xFF6B46C1),
    Color(0xFF4C1D95),
  ];

  static const List<Color> purpleBlueGradient = [
    Color(0xFF6B46C1),
    Color(0xFF3B82F6),
  ];

  // ===== USAGE EXAMPLES =====
  /*
  Primary Colors Usage:
  - primaryColor: Main buttons, active states, brand elements
  - primaryDark: Hover states, pressed buttons
  - primaryLight: Subtle highlights, disabled states
  
  Secondary Colors Usage:
  - secondaryColor: Call-to-action buttons, special offers
  - secondaryDark: Hover states for secondary elements
  - secondaryLight: Background highlights
  
  Accent Colors Usage:
  - accentColor: Special features, premium elements
  - accentDark: Dark mode accents
  - accentLight: Light backgrounds
  
  Text Colors Usage:
  - textPrimary: Headings, important text
  - textSecondary: Body text, descriptions
  - textTertiary: Captions, metadata
  - textDisabled: Inactive elements
  
  Status Colors Usage:
  - successColor: Success messages, approved states
  - errorColor: Error messages, rejected states
  - warningColor: Warning messages, pending states
  - infoColor: Information messages, neutral states
  */
}
