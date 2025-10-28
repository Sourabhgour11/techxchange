import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/otp_provider.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_languages.dart';
import '../../utilities/app_routes.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final String otpType;

  const OtpScreen({super.key, required this.email, this.otpType = 'email'});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeProvider();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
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

  void _initializeProvider() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Email and type are already set in the provider when created
      // No need to set them again here
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Consumer<OtpProvider>(
        builder: (context, otpProvider, child) {
          return AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SafeArea(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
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
                          const SizedBox(height: 40),
                          _buildHeader(),
                          const SizedBox(height: 30),
                          _buildOtpForm(otpProvider),
                          const SizedBox(height: 30),
                          _buildResendSection(otpProvider),
                          const SizedBox(height: 30),
                          _buildVerifyButton(otpProvider),
                          const SizedBox(height: 20),
                          _buildBackToLoginButton(),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Logo/Icon
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryColor.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 0,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(Icons.verified_user, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 24),
        // Title
        Text(
          AppLanguages.verifyOTP,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.textColor,
          ),
        ),
        const SizedBox(height: 12),
        // Subtitle
        Consumer<OtpProvider>(
          builder: (context, otpProvider, child) {
            return Text(
              otpProvider.otpType == 'email'
                  ? 'We have sent a verification code to:-${otpProvider.email}'
                  : 'We have sent a verification code to:-${otpProvider.email}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 16,
                color: AppColors.textSecondaryColor,
                height: 1.5,
              ),
            );
          },
        ),
        const SizedBox(height: 15),
        Text(
          'Please enter the 6-digit code below',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            color: AppColors.textSecondaryColor.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpForm(OtpProvider otpProvider) {
    return Form(
      key: otpProvider.formKey,
      child: Column(
        children: [
          // OTP Input Fields
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(6, (index) {
              return _buildOtpField(otpProvider, index);
            }),
          ),
          const SizedBox(height: 20),
          // Error Message
          if (otpProvider.errorMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.errorColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.errorColor.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: AppColors.errorColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      otpProvider.errorMessage!,
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                        color: AppColors.errorColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // Success Message
          if (otpProvider.successMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.greenColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.greenColor.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: AppColors.greenColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      otpProvider.successMessage!,
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                        color: AppColors.greenColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOtpField(OtpProvider otpProvider, int index) {
    return Container(
      width: 45,
      height: 55,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: otpProvider.otpControllers[index].text.isNotEmpty
              ? AppColors.primaryColor
              : AppColors.borderColor,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextFormField(
        controller: otpProvider.otpControllers[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.textColor,
        ),
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (value) {
          otpProvider.onOtpChanged(value, index, context);
          setState(() {}); // Rebuild to update border color
        },
        onFieldSubmitted: (value) {
          if (value.isNotEmpty && index < 5) {
            FocusScope.of(context).nextFocus();
          }
        },
        onTap: () {
          // Select all text when tapped
          otpProvider.otpControllers[index].selection = TextSelection(
            baseOffset: 0,
            extentOffset: otpProvider.otpControllers[index].text.length,
          );
        },
      ),
    );
  }

  Widget _buildResendSection(OtpProvider otpProvider) {
    return Column(
      children: [
        Text(
          "Didn't receive the code?",
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            color: AppColors.textSecondaryColor,
          ),
        ),
        const SizedBox(height: 8),
        if (otpProvider.resendCountdown > 0)
          Text(
            'Resend code in ${otpProvider.resendCountdown}s',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 14,
              color: AppColors.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          )
        else
          TextButton(
            onPressed: otpProvider.isResending
                ? null
                : () => otpProvider.resendOtpWithContext(context),
            child: otpProvider.isResending
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryColor,
                      ),
                    ),
                  )
                : Text(
                    'Resend Code',
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryColor,
                    ),
                  ),
          ),
      ],
    );
  }

  Widget _buildVerifyButton(OtpProvider otpProvider) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: otpProvider.isLoading
            ? null
            : () => otpProvider.verifyOtp(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: otpProvider.isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                'Verify OTP',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildBackToLoginButton() {
    return TextButton(
      onPressed: () {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      },
      child: Text(
        'Back to Login',
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 14,
          color: AppColors.textSecondaryColor,
        ),
      ),
    );
  }
}
