import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/reset_password_provider.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_languages.dart';
import '../../utilities/app_routes.dart';
import '../../utilities/app_Images.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ResetPasswordProvider(),
      child: Consumer<ResetPasswordProvider>(
        builder: (context, resetPasswordProvider, child) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFF9FAFB), // Light background
                    const Color(0xFFE3F2FD), // Light blue tint
                    const Color(
                      0xFF1E88E5,
                    ).withOpacity(0.05), // Primary blue tint
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimation,
                        child: SlideTransition(
                          position: _slideAnimation,
                          child: Column(
                            children: [
                              const SizedBox(height: 40),
                              _buildHeader(),
                              const SizedBox(height: 40),
                              _buildResetPasswordForm(resetPasswordProvider),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Back button
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 0,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_ios,
                  color: AppColors.primaryColor,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Logo
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.rectangle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E88E5).withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRect(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                shape: BoxShape.rectangle,
                color: AppColors.whiteColor,
              ),
              child: Center(
                child: Image.asset(
                  AppImages.logo,
                  width: 100,
                  height: 100,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Title
        Text(
          AppLanguages.resetPasswordTitle,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.textColor,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),

        // Subtitle
        Text(
          AppLanguages.resetPasswordSubtitle,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondaryColor,
            letterSpacing: 0.2,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildResetPasswordForm(ResetPasswordProvider resetPasswordProvider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: resetPasswordProvider.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // New Password field
            _buildNewPasswordField(resetPasswordProvider),
            const SizedBox(height: 16),

            // Password strength indicator
            _buildPasswordStrengthIndicator(resetPasswordProvider),
            const SizedBox(height: 20),

            // Confirm Password field
            _buildConfirmPasswordField(resetPasswordProvider),
            const SizedBox(height: 20),

            // Password requirements
            _buildPasswordRequirements(),
            const SizedBox(height: 24),

            // Error message
            if (resetPasswordProvider.errorMessage != null)
              _buildErrorMessage(resetPasswordProvider.errorMessage!),

            const SizedBox(height: 24),

            // Reset password button
            _buildResetPasswordButton(resetPasswordProvider),

            const SizedBox(height: 20),

            // Back to login
            _buildBackToLoginButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildNewPasswordField(ResetPasswordProvider resetPasswordProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.newPassword,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: resetPasswordProvider.newPasswordController,
          obscureText: !resetPasswordProvider.isPasswordVisible,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            resetPasswordProvider.clearError();
          },
          validator: resetPasswordProvider.validatePassword,
          decoration: InputDecoration(
            hintText: AppLanguages.enterNewPassword,
            hintStyle: TextStyle(
              fontFamily: AppFonts.fontFamily,
              color: AppColors.textSecondaryColor,
            ),
            prefixIcon: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.lock_outline,
                color: AppColors.primaryColor,
                size: 20,
              ),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                resetPasswordProvider.isPasswordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.primaryColor,
              ),
              onPressed: resetPasswordProvider.togglePasswordVisibility,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.lightGreyColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.lightGreyColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.errorColor),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.errorColor, width: 2),
            ),
            filled: true,
            fillColor: AppColors.backgroundColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
          ),
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 16,
            color: AppColors.textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmPasswordField(
    ResetPasswordProvider resetPasswordProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.confirmPassword,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: resetPasswordProvider.confirmPasswordController,
          obscureText: !resetPasswordProvider.isConfirmPasswordVisible,
          textInputAction: TextInputAction.done,
          onChanged: (value) {
            resetPasswordProvider.clearError();
          },
          onFieldSubmitted: (value) =>
              resetPasswordProvider.resetPassword(context),
          validator: resetPasswordProvider.validateConfirmPassword,
          decoration: InputDecoration(
            hintText: AppLanguages.confirmNewPassword,
            hintStyle: TextStyle(
              fontFamily: AppFonts.fontFamily,
              color: AppColors.textSecondaryColor,
            ),
            prefixIcon: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.lock_outline,
                color: AppColors.primaryColor,
                size: 20,
              ),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                resetPasswordProvider.isConfirmPasswordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.primaryColor,
              ),
              onPressed: resetPasswordProvider.toggleConfirmPasswordVisibility,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.lightGreyColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.lightGreyColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.errorColor),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.errorColor, width: 2),
            ),
            filled: true,
            fillColor: AppColors.backgroundColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
          ),
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 16,
            color: AppColors.textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordStrengthIndicator(
    ResetPasswordProvider resetPasswordProvider,
  ) {
    if (resetPasswordProvider.newPasswordController.text.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Password Strength: ',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondaryColor,
              ),
            ),
            Text(
              resetPasswordProvider.passwordStrengthText,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: resetPasswordProvider.passwordStrengthColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 4,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: AppColors.lightGreyColor,
          ),
          child: Row(
            children: List.generate(4, (index) {
              bool isActive =
                  index < resetPasswordProvider.passwordStrength.index;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index < 3 ? 2 : 0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: isActive
                        ? resetPasswordProvider.passwordStrengthColor
                        : AppColors.lightGreyColor,
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordRequirements() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLanguages.passwordRequirements,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          _buildRequirementItem('At least 8 characters long'),
          _buildRequirementItem('Contains uppercase and lowercase letters'),
          _buildRequirementItem('Contains at least one number'),
          _buildRequirementItem('Contains at least one special character'),
        ],
      ),
    );
  }

  Widget _buildRequirementItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 16,
            color: AppColors.primaryColor.withOpacity(0.7),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 12,
                color: AppColors.textSecondaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResetPasswordButton(
    ResetPasswordProvider resetPasswordProvider,
  ) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryColor,
            AppColors.primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: resetPasswordProvider.isLoading
              ? null
              : () => resetPasswordProvider.resetPassword(context),
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: resetPasswordProvider.isLoading
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: AppColors.whiteColor,
                          strokeWidth: 2.5,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Resetting...',
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.whiteColor,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock_reset,
                        color: AppColors.whiteColor,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        AppLanguages.resetPasswordButton,
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.whiteColor,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackToLoginButton() {
    return Center(
      child: TextButton(
        onPressed: () => Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.login,
          (route) => false,
        ),
        child: Text(
          AppLanguages.backToLoginReset,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorMessage(String errorMessage) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.errorColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.errorColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AppColors.errorColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              errorMessage,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.errorColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
