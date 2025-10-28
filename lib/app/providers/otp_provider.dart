import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utilities/app_routes.dart';
import '../utilities/app_api_url.dart';
import '../utilities/app_snackbar.dart';
import '../utilities/app_localstorage.dart';
import '../utilities/app_fonts.dart';
import '../utilities/app_colors.dart';
import '../model/app_check_api_status.dart';

class OtpProvider extends ChangeNotifier {
  // Form controllers
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // State variables
  bool _isLoading = false;
  bool _isResending = false;
  String? _errorMessage;
  String? _successMessage;
  int _resendCountdown = 0;
  Timer? _resendTimer;
  String _email = '';
  String _otpType = 'email'; // 'email' or 'phone'
  int _userId = 0;

  // Getters
  List<TextEditingController> get otpControllers => _otpControllers;
  bool get isLoading => _isLoading;
  bool get isResending => _isResending;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  int get resendCountdown => _resendCountdown;
  String get email => _email;
  String get otpType => _otpType;

  // Set email and OTP type
  void setEmailAndType(String email, String type) {
    _email = email;
    _otpType = type;
    notifyListeners();
  }

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set resending state
  void setResending(bool resending) {
    _isResending = resending;
    notifyListeners();
  }

  // Set error message
  void setError(String? error) {
    _errorMessage = error;
    _successMessage = null;
    notifyListeners();
  }

  // Set success message
  void setSuccess(String? success) {
    _successMessage = success;
    _errorMessage = null;
    notifyListeners();
  }

  // Clear messages
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }

  // Get OTP code from controllers
  String getOtpCode() {
    return _otpControllers.map((controller) => controller.text).join();
  }

  // Validate OTP
  bool validateOtp() {
    final otpCode = getOtpCode();
    return otpCode.length == 6 && RegExp(r'^\d{6}$').hasMatch(otpCode);
  }

  // Verify OTP
  Future<bool> verifyOtp(BuildContext context) async {
    setLoading(true);
    clearError();

    try {
      // Validate OTP
      if (!validateOtp()) {
        setError('Please enter a valid 6-digit OTP code');
        setLoading(false);
        return false;
      }

      dynamic userData = jsonDecode(await AppLocalStorage.getUserData());
      print('userData: $userData');

      if (userData['userDataArray'] != null) {
        _userId = userData['userDataArray']['user_id'];
        print('User Id: $_userId');
      }

      // Prepare OTP verification data
      final otpData = {'user_id': _userId, 'otp': getOtpCode()};

      // Make API call to verify OTP
      final response = await http.post(
        Uri.parse(AppApiUrl.otpVerify),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(otpData),
      );

      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);
        print('Response Data: $responseData');
        if (responseData['success'] == true) {
          // Store updated user data if provided
          if (responseData['userDataArray'] != null) {
            await AppLocalStorage.setUserData(jsonEncode(responseData));
          }

          setLoading(false);

          // Show success popup
          if (context.mounted) {
            _showSuccessDialog(context);
          }
          return true;
        } else {
          AppSnackbar.showError(context, message: responseData['msg'][0]);
          setLoading(false);
          return false;
        }
      } else {
        AppSnackbar.showError(
          context,
          message: 'Server error. Please try again later.',
        );
        setLoading(false);
        return false;
      }
    } catch (e) {
      AppSnackbar.showError(context, message: e.toString());
      setLoading(false);
      return false;
    }
  }

  // Resend OTP (without context)
  Future<void> resendOtp() async {
    await _performResendOtp();
  }

  // Resend OTP (with context for better error handling)
  Future<void> resendOtpWithContext(BuildContext context) async {
    await _performResendOtp(context: context);
  }

  // Internal method to perform resend OTP
  Future<void> _performResendOtp({BuildContext? context}) async {
    if (_resendCountdown > 0) return;

    setResending(true);
    clearError();

    dynamic userData = jsonDecode(await AppLocalStorage.getUserData());
    print('userData: $userData');
    if (userData['userDataArray'] != null) {
      _userId = userData['userDataArray']['user_id'];
      print('User Id: $_userId');
    }

    try {
      // Prepare resend OTP data
      final resendData = {'user_id': _userId};

      // Make API call to resend OTP
      final response = await http.post(
        Uri.parse(AppApiUrl.resendOtp),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(resendData),
      );
      print('response: ${response.body}');
      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          if (context != null) {
            AppSnackbar.showSuccess(context, message: responseData['msg'][0]);
          }
          setResending(false);

          // Clear OTP fields when resending
          clearOtpFields();

          // Start countdown timer
          _startResendCountdown();
        } else {
          if (context != null) {
            AppSnackbar.showError(
              context,
              message:
                  responseData['msg'][0] ??
                  'Failed to resend OTP. Please try again.',
            );
          }
          setResending(false);
        }
      } else {
        if (context != null) {
          AppSnackbar.showError(
            context,
            message: 'Server error. Please try again later.',
          );
        }
        setResending(false);
      }
    } catch (e) {
      if (context != null) {
        AppSnackbar.showError(
          context,
          message:
              'Failed to resend OTP. Please check your internet connection and try again.',
        );
      }
      setResending(false);
    }
  }

  // Start resend countdown
  void _startResendCountdown() {
    _resendCountdown = 60; // 60 seconds countdown
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        _resendCountdown--;
        notifyListeners();
      } else {
        timer.cancel();
        _resendTimer = null;
        notifyListeners();
      }
    });
  }

  // Clear OTP fields
  void clearOtpFields() {
    for (var controller in _otpControllers) {
      controller.clear();
    }
    notifyListeners();
  }

  // Clear OTP fields and reset form
  void resetOtpForm() {
    clearOtpFields();
    clearError();
    clearSuccess();
    notifyListeners();
  }

  // Check if OTP is complete
  bool isOtpComplete() {
    return getOtpCode().length == 6;
  }

  // Get formatted OTP for display
  String getFormattedOtp() {
    final otp = getOtpCode();
    if (otp.length == 6) {
      return '${otp.substring(0, 3)} ${otp.substring(3, 6)}';
    }
    return otp;
  }

  // Show success dialog
  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 10,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.greenColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.greenColor.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: AppColors.greenColor,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                Text(
                  'Account Created Successfully!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textColor,
                  ),
                ),
                const SizedBox(height: 16),

                // Message
                Text(
                  'Your account created successfully please wait for admin approval',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 16,
                    color: AppColors.textSecondaryColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),

                // OK Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // Close dialog
                      Navigator.pushReplacementNamed(context, AppRoutes.login);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.greenColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'OK',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Auto-focus next field
  void onOtpChanged(String value, int index, BuildContext context) {
    if (value.isNotEmpty && index < _otpControllers.length - 1) {
      FocusScope.of(context).nextFocus();
    }
  }

  // Handle backspace
  void onOtpBackspace(int index, BuildContext context) {
    if (_otpControllers[index].text.isEmpty && index > 0) {
      FocusScope.of(context).previousFocus();
    }
  }

  // Clear form
  void clearForm() {
    clearOtpFields();
    _isLoading = false;
    _isResending = false;
    _errorMessage = null;
    _successMessage = null;
    _resendCountdown = 0;
    _resendTimer?.cancel();
    _resendTimer = null;
    notifyListeners();
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    _resendTimer?.cancel();
    super.dispose();
  }
}
