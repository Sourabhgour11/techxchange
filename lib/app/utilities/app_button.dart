import 'package:flutter/material.dart';
import 'app_fonts.dart';
import 'app_colors.dart';

enum AppButtonType {
  primary,
  secondary,
  outline,
  text,
  success,
  warning,
  error,
}

enum AppButtonSize { small, medium, large }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final AppButtonSize size;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final Widget? child;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double? elevation;
  final TextStyle? textStyle;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = AppButtonType.primary,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.isFullWidth = false,
    this.icon,
    this.child,
    this.padding,
    this.width,
    this.height,
    this.borderRadius,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.elevation,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isFullWidth ? double.infinity : width,
      height: height ?? _getHeight(),
      child: Container(
        decoration: _getContainerDecoration(),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: _getButtonStyle(),
          child: _buildButtonContent(),
        ),
      ),
    );
  }

  Widget _buildButtonContent() {
    if (isLoading) {
      return SizedBox(
        width: _getIconSize(),
        height: _getIconSize(),
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(_getTextColor()),
        ),
      );
    }

    if (child != null) {
      return child!;
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: _getIconSize(), color: _getTextColor()),
          SizedBox(width: 8),
          Text(text, style: _getTextStyle()),
        ],
      );
    }

    return Text(text, style: _getTextStyle());
  }

  ButtonStyle _getButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: _getBackgroundColor(),
      foregroundColor: _getTextColor(),
      elevation: elevation ?? _getElevation(),
      padding: padding ?? _getPadding(),
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? _getBorderRadius(),
        side: type == AppButtonType.outline
            ? BorderSide.none
            : _getBorderSide(),
      ),
      textStyle: _getTextStyle(),
    );
  }

  BoxDecoration? _getContainerDecoration() {
    if (type == AppButtonType.text) {
      return null;
    }

    if (type == AppButtonType.outline) {
      return BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryColor.withOpacity(0.05),
            AppColors.primaryColor.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: borderRadius ?? _getBorderRadius(),
        border: Border.all(color: AppColors.primaryColor, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.1),
            blurRadius: 4,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      );
    }

    switch (type) {
      case AppButtonType.primary:
        return BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.purpleGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: borderRadius ?? _getBorderRadius(),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        );
      case AppButtonType.secondary:
        return BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.purpleBlueGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: borderRadius ?? _getBorderRadius(),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondaryColor.withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        );
      case AppButtonType.success:
        return BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.successColor, AppColors.successDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: borderRadius ?? _getBorderRadius(),
          boxShadow: [
            BoxShadow(
              color: AppColors.successColor.withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        );
      case AppButtonType.warning:
        return BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.warningColor, AppColors.warningDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: borderRadius ?? _getBorderRadius(),
          boxShadow: [
            BoxShadow(
              color: AppColors.warningColor.withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        );
      case AppButtonType.error:
        return BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.errorColor, AppColors.errorDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: borderRadius ?? _getBorderRadius(),
          boxShadow: [
            BoxShadow(
              color: AppColors.errorColor.withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        );
      default:
        return null;
    }
  }

  Color _getBackgroundColor() {
    if (backgroundColor != null) return backgroundColor!;

    switch (type) {
      case AppButtonType.primary:
        return Colors.transparent; // Use gradient instead
      case AppButtonType.secondary:
        return Colors.transparent; // Use gradient instead
      case AppButtonType.outline:
        return Colors.transparent;
      case AppButtonType.text:
        return Colors.transparent;
      case AppButtonType.success:
        return Colors.transparent; // Use gradient instead
      case AppButtonType.warning:
        return Colors.transparent; // Use gradient instead
      case AppButtonType.error:
        return Colors.transparent; // Use gradient instead
    }
  }

  Color _getTextColor() {
    if (textColor != null) return textColor!;

    switch (type) {
      case AppButtonType.primary:
      case AppButtonType.secondary:
      case AppButtonType.success:
      case AppButtonType.warning:
      case AppButtonType.error:
        return Colors.white;
      case AppButtonType.outline:
        return AppColors.primaryColor;
      case AppButtonType.text:
        return AppColors.primaryColor;
    }
  }

  BorderSide _getBorderSide() {
    if (borderColor != null) {
      return BorderSide(color: borderColor!, width: 2.0);
    }

    switch (type) {
      case AppButtonType.outline:
        return BorderSide(color: AppColors.primaryColor, width: 2.0);
      case AppButtonType.text:
        return BorderSide.none;
      default:
        return BorderSide.none;
    }
  }

  double _getElevation() {
    switch (type) {
      case AppButtonType.text:
        return 0;
      case AppButtonType.outline:
        return 0;
      default:
        return 2;
    }
  }

  EdgeInsetsGeometry _getPadding() {
    switch (size) {
      case AppButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 8);
      case AppButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
      case AppButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 16);
    }
  }

  double _getHeight() {
    switch (size) {
      case AppButtonSize.small:
        return 36;
      case AppButtonSize.medium:
        return 48;
      case AppButtonSize.large:
        return 56;
    }
  }

  double _getIconSize() {
    switch (size) {
      case AppButtonSize.small:
        return 16;
      case AppButtonSize.medium:
        return 20;
      case AppButtonSize.large:
        return 24;
    }
  }

  BorderRadius _getBorderRadius() {
    switch (size) {
      case AppButtonSize.small:
        return BorderRadius.circular(8);
      case AppButtonSize.medium:
        return BorderRadius.circular(12);
      case AppButtonSize.large:
        return BorderRadius.circular(16);
    }
  }

  TextStyle _getTextStyle() {
    if (textStyle != null) return textStyle!;

    final baseStyle = TextStyle(
      fontFamily: AppFonts.fontFamily,
      color: _getTextColor(),
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
    );

    switch (size) {
      case AppButtonSize.small:
        return baseStyle.copyWith(fontSize: 12, shadows: _getTextShadows());
      case AppButtonSize.medium:
        return baseStyle.copyWith(fontSize: 14, shadows: _getTextShadows());
      case AppButtonSize.large:
        return baseStyle.copyWith(fontSize: 16, shadows: _getTextShadows());
    }
  }

  List<Shadow>? _getTextShadows() {
    if (type == AppButtonType.outline || type == AppButtonType.text) {
      return null;
    }

    return [
      Shadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 2,
        offset: const Offset(0, 1),
      ),
    ];
  }
}

// Convenience constructors for common button types
class AppButtonPrimary extends AppButton {
  const AppButtonPrimary({
    super.key,
    required super.text,
    super.onPressed,
    super.size,
    super.isLoading,
    super.isFullWidth,
    super.icon,
    super.child,
    super.padding,
    super.width,
    super.height,
    super.borderRadius,
    super.elevation,
    super.textStyle,
  }) : super(type: AppButtonType.primary);
}

class AppButtonSecondary extends AppButton {
  const AppButtonSecondary({
    super.key,
    required super.text,
    super.onPressed,
    super.size,
    super.isLoading,
    super.isFullWidth,
    super.icon,
    super.child,
    super.padding,
    super.width,
    super.height,
    super.borderRadius,
    super.elevation,
    super.textStyle,
  }) : super(type: AppButtonType.secondary);
}

class AppButtonOutline extends AppButton {
  const AppButtonOutline({
    super.key,
    required super.text,
    super.onPressed,
    super.size,
    super.isLoading,
    super.isFullWidth,
    super.icon,
    super.child,
    super.padding,
    super.width,
    super.height,
    super.borderRadius,
    super.borderColor,
    super.textStyle,
  }) : super(type: AppButtonType.outline);
}

class AppButtonText extends AppButton {
  const AppButtonText({
    super.key,
    required super.text,
    super.onPressed,
    super.size,
    super.isLoading,
    super.isFullWidth,
    super.icon,
    super.child,
    super.padding,
    super.width,
    super.height,
    super.textStyle,
  }) : super(type: AppButtonType.text);
}
