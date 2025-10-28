import 'package:flutter/material.dart';
import 'app_fonts.dart';

enum SnackBarType { success, error, warning, info }

class AppSnackbar {
  static OverlayEntry? _overlayEntry;
  static bool _isShowing = false;
  static BuildContext? _rootContext;

  /// Set the root context for fallback snackbar display
  static void setRootContext(BuildContext context) {
    _rootContext = context;
  }

  /// Clear the root context
  static void clearRootContext() {
    _rootContext = null;
  }

  /// Shows a beautiful top snackbar with custom styling
  static void showTopSnackBar(
    BuildContext context, {
    required String message,
    String? title,
    SnackBarType type = SnackBarType.info,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onTap,
    bool showCloseButton = true,
    bool showIcon = true,
    IconData? customIcon,
    Color? backgroundColor,
    Color? textColor,
    Color? iconColor,
    double? borderRadius,
    EdgeInsets? margin,
    EdgeInsets? padding,
    double? elevation,
    bool dismissible = true,
    VoidCallback? onDismissed,
  }) {
    // Check if context is valid and mounted
    if (!context.mounted) {
      print('AppSnackbar: Context is not mounted, skipping snackbar');
      return;
    }

    // Additional safety check for context validity
    try {
      // Try to access MediaQuery to ensure context is valid
      MediaQuery.of(context);
    } catch (e) {
      print('AppSnackbar: Context is invalid, skipping snackbar: $e');
      return;
    }

    // Check if we're in a valid widget tree
    try {
      // Try to find the nearest Scaffold to ensure we're in a valid context
      Scaffold.maybeOf(context);
    } catch (e) {
      print('AppSnackbar: No Scaffold found, trying root context: $e');
      if (_rootContext != null && _rootContext!.mounted) {
        _showFallbackSnackbar(_rootContext!, message, type);
      }
      return;
    }

    // Check if overlay is available
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) {
      print('AppSnackbar: No overlay available, trying root context');
      if (_rootContext != null && _rootContext!.mounted) {
        _showFallbackSnackbar(_rootContext!, message, type);
      } else {
        _showFallbackSnackbar(context, message, type);
      }
      return;
    }

    // Additional check: ensure the overlay is still valid
    // Note: We'll rely on the try-catch around overlay.insert() for error handling

    // Remove existing snackbar if showing
    if (_isShowing) {
      hideTopSnackBar();
    }

    _isShowing = true;

    // Get theme colors based on type
    final theme = _getThemeForType(type, backgroundColor, textColor, iconColor);

    // Create overlay entry
    _overlayEntry = OverlayEntry(
      builder: (context) => _TopSnackBarWidget(
        message: message,
        title: title,
        type: type,
        theme: theme,
        duration: duration,
        onTap: onTap,
        showCloseButton: showCloseButton,
        showIcon: showIcon,
        customIcon: customIcon,
        borderRadius: borderRadius ?? 10.0,
        margin: margin ?? const EdgeInsets.all(10),
        padding: padding ?? const EdgeInsets.all(10),
        elevation: elevation ?? 8.0,
        dismissible: dismissible,
        onDismissed: onDismissed,
        onHide: () {
          _isShowing = false;
          _overlayEntry?.remove();
          _overlayEntry = null;
        },
      ),
    );

    // Insert overlay with error handling
    try {
      overlay.insert(_overlayEntry!);
    } catch (e) {
      print('AppSnackbar: Error inserting overlay: $e');
      _isShowing = false;
      _overlayEntry = null;
      _showFallbackSnackbar(context, message, type);
    }
  }

  /// Shows a success snackbar
  static void showSuccess(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onTap,
    bool showCloseButton = true,
  }) {
    showTopSnackBar(
      context,
      message: message,
      title: title,
      type: SnackBarType.success,
      duration: duration,
      onTap: onTap,
      showCloseButton: showCloseButton,
    );
  }

  /// Shows an error snackbar
  static void showError(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onTap,
    bool showCloseButton = true,
  }) {
    showTopSnackBar(
      context,
      message: message,
      title: title,
      type: SnackBarType.error,
      duration: duration,
      onTap: onTap,
      showCloseButton: showCloseButton,
    );
  }

  /// Shows a warning snackbar
  static void showWarning(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onTap,
    bool showCloseButton = true,
  }) {
    showTopSnackBar(
      context,
      message: message,
      title: title,
      type: SnackBarType.warning,
      duration: duration,
      onTap: onTap,
      showCloseButton: showCloseButton,
    );
  }

  /// Shows an info snackbar
  static void showInfo(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onTap,
    bool showCloseButton = true,
  }) {
    showTopSnackBar(
      context,
      message: message,
      title: title,
      type: SnackBarType.info,
      duration: duration,
      onTap: onTap,
      showCloseButton: showCloseButton,
    );
  }

  /// Shows a loading snackbar
  static void showLoading(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
    bool showCloseButton = false,
  }) {
    showTopSnackBar(
      context,
      message: message,
      title: title,
      type: SnackBarType.info,
      duration: duration,
      showCloseButton: showCloseButton,
      customIcon: Icons.hourglass_empty_rounded,
    );
  }

  /// Shows a custom snackbar with gradient
  static void showCustom(
    BuildContext context, {
    required String message,
    String? title,
    required Color backgroundColor,
    Color? textColor,
    Color? iconColor,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onTap,
    bool showCloseButton = true,
  }) {
    showTopSnackBar(
      context,
      message: message,
      title: title,
      backgroundColor: backgroundColor,
      textColor: textColor,
      iconColor: iconColor,
      customIcon: icon,
      duration: duration,
      onTap: onTap,
      showCloseButton: showCloseButton,
    );
  }

  /// Safe method that always uses ScaffoldMessenger (no overlay)
  static void showSafe(
    BuildContext context, {
    required String message,
    String? title,
    SnackBarType type = SnackBarType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (!context.mounted) return;

    try {
      _showFallbackSnackbar(context, message, type);
    } catch (e) {
      print('AppSnackbar: Error showing safe snackbar: $e');
    }
  }

  /// Hides the current top snackbar
  static void hideTopSnackBar() {
    if (_isShowing && _overlayEntry != null) {
      _overlayEntry?.remove();
      _overlayEntry = null;
      _isShowing = false;
    }
  }

  /// Fallback method to show snackbar using ScaffoldMessenger when Overlay is not available
  static void _showFallbackSnackbar(
    BuildContext context,
    String message,
    SnackBarType type,
  ) {
    if (!context.mounted) return;

    Color backgroundColor;
    Color textColor = Colors.white;
    IconData icon;

    switch (type) {
      case SnackBarType.success:
        backgroundColor = const Color(0xFF10B981);
        icon = Icons.check_circle_rounded;
        break;
      case SnackBarType.error:
        backgroundColor = const Color(0xFFEF4444);
        icon = Icons.error_rounded;
        break;
      case SnackBarType.warning:
        backgroundColor = const Color(0xFFF59E0B);
        icon = Icons.warning_rounded;
        break;
      case SnackBarType.info:
        backgroundColor = const Color(0xFF3B82F6);
        icon = Icons.info_rounded;
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: textColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  color: textColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
      ),
    );
  }

  /// Gets theme colors based on snackbar type
  static _SnackBarTheme _getThemeForType(
    SnackBarType type,
    Color? backgroundColor,
    Color? textColor,
    Color? iconColor,
  ) {
    switch (type) {
      case SnackBarType.success:
        return _SnackBarTheme(
          backgroundColor:
              backgroundColor ?? const Color(0xFF10B981), // Emerald 500
          textColor: textColor ?? const Color(0xFFFFFFFF),
          iconColor: iconColor ?? const Color(0xFFFFFFFF),
          icon: Icons.check_circle_rounded,
        );
      case SnackBarType.error:
        return _SnackBarTheme(
          backgroundColor:
              backgroundColor ?? const Color(0xFFEF4444), // Red 500
          textColor: textColor ?? const Color(0xFFFFFFFF),
          iconColor: iconColor ?? const Color(0xFFFFFFFF),
          icon: Icons.error_rounded,
        );
      case SnackBarType.warning:
        return _SnackBarTheme(
          backgroundColor:
              backgroundColor ?? const Color(0xFFF59E0B), // Amber 500
          textColor: textColor ?? const Color(0xFFFFFFFF),
          iconColor: iconColor ?? const Color(0xFFFFFFFF),
          icon: Icons.warning_rounded,
        );
      case SnackBarType.info:
        return _SnackBarTheme(
          backgroundColor:
              backgroundColor ?? const Color(0xFF3B82F6), // Blue 500
          textColor: textColor ?? const Color(0xFFFFFFFF),
          iconColor: iconColor ?? const Color(0xFFFFFFFF),
          icon: Icons.info_rounded,
        );
    }
  }
}

class _SnackBarTheme {
  final Color backgroundColor;
  final Color textColor;
  final Color iconColor;
  final IconData icon;

  _SnackBarTheme({
    required this.backgroundColor,
    required this.textColor,
    required this.iconColor,
    required this.icon,
  });
}

class _TopSnackBarWidget extends StatefulWidget {
  final String message;
  final String? title;
  final SnackBarType type;
  final _SnackBarTheme theme;
  final Duration duration;
  final VoidCallback? onTap;
  final bool showCloseButton;
  final bool showIcon;
  final IconData? customIcon;
  final double borderRadius;
  final EdgeInsets margin;
  final EdgeInsets padding;
  final double elevation;
  final bool dismissible;
  final VoidCallback? onDismissed;
  final VoidCallback onHide;

  const _TopSnackBarWidget({
    required this.message,
    this.title,
    required this.type,
    required this.theme,
    required this.duration,
    this.onTap,
    required this.showCloseButton,
    required this.showIcon,
    this.customIcon,
    required this.borderRadius,
    required this.margin,
    required this.padding,
    required this.elevation,
    required this.dismissible,
    this.onDismissed,
    required this.onHide,
  });

  @override
  State<_TopSnackBarWidget> createState() => _TopSnackBarWidgetState();
}

class _TopSnackBarWidgetState extends State<_TopSnackBarWidget>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();
    _scheduleAutoHide();
  }

  void _initializeAnimations() {
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -1.2), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.elasticOut),
        );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutQuart),
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.elasticOut),
    );
  }

  void _startAnimations() {
    _slideController.forward();
    _fadeController.forward();
  }

  void _scheduleAutoHide() {
    Future.delayed(widget.duration, () {
      if (mounted) {
        _hideSnackBar();
      }
    });
  }

  void _hideSnackBar() {
    _slideController.reverse().then((_) {
      _fadeController.reverse().then((_) {
        widget.onDismissed?.call();
        widget.onHide();
      });
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 10,
      left: widget.margin.left,
      right: widget.margin.right,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Material(
              color: Colors.transparent,
              elevation: 0,
              child: GestureDetector(
                onTap: widget.onTap,
                onPanUpdate: widget.dismissible ? _handlePanUpdate : null,
                onPanEnd: widget.dismissible ? _handlePanEnd : null,
                child: Container(
                  margin: widget.margin,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        widget.theme.backgroundColor,
                        widget.theme.backgroundColor.withOpacity(0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: Border.all(
                      color: widget.theme.backgroundColor.withOpacity(0.9),
                      width: 1,
                    ),
                    boxShadow: [
                      // Main shadow
                      BoxShadow(
                        color: widget.theme.backgroundColor.withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 0,
                        offset: const Offset(0, 8),
                      ),
                      // Soft shadow
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 30,
                        spreadRadius: 0,
                        offset: const Offset(0, 4),
                      ),
                      // Highlight shadow
                      BoxShadow(
                        color: Colors.white.withOpacity(0.1),
                        blurRadius: 1,
                        spreadRadius: 0,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          // Icon with enhanced design
                          if (widget.showIcon) ...[
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    widget.theme.iconColor.withOpacity(0.15),
                                    widget.theme.iconColor.withOpacity(0.25),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: widget.theme.iconColor.withOpacity(
                                    0.2,
                                  ),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: widget.theme.iconColor.withOpacity(
                                      0.1,
                                    ),
                                    blurRadius: 8,
                                    spreadRadius: 0,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                widget.customIcon ?? widget.theme.icon,
                                color: widget.theme.iconColor,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                          ],

                          // Content with enhanced typography
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (widget.title != null) ...[
                                  Text(
                                    widget.title!,
                                    style: TextStyle(
                                      fontFamily: AppFonts.fontFamily,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: widget.theme.textColor,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                ],
                                Text(
                                  widget.message,
                                  style: TextStyle(
                                    fontFamily: AppFonts.fontFamily,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: widget.theme.textColor.withOpacity(
                                      0.95,
                                    ),
                                    height: 1.4,
                                    letterSpacing: 0.1,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Enhanced close button
                          if (widget.showCloseButton) ...[
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: _hideSnackBar,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: widget.theme.textColor.withOpacity(
                                    0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: widget.theme.textColor.withOpacity(
                                      0.2,
                                    ),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.close_rounded,
                                  color: widget.theme.textColor.withOpacity(
                                    0.8,
                                  ),
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    // Handle swipe to dismiss
    if (details.delta.dy < -5) {
      _hideSnackBar();
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    // Handle swipe to dismiss
    if (details.velocity.pixelsPerSecond.dy < -500) {
      _hideSnackBar();
    }
  }
}
