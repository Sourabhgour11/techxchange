import 'dart:convert';
import 'package:TechXChange/app/utilities/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../utilities/app_api_url.dart';
import '../utilities/app_localstorage.dart';
import '../utilities/app_snackbar.dart';

class ResetPasswordProvider extends ChangeNotifier {
  // Form controllers
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // State variables
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isPasswordReset = false;
  String? _errorMessage;
  String? _successMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isPasswordVisible => _isPasswordVisible;
  bool get isConfirmPasswordVisible => _isConfirmPasswordVisible;
  bool get isPasswordReset => _isPasswordReset;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // Toggle password visibility
  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  // Toggle confirm password visibility
  void toggleConfirmPasswordVisibility() {
    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
    notifyListeners();
  }

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set password reset state
  void setPasswordReset(bool reset) {
    _isPasswordReset = reset;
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

  // Password validation
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters long';
    }

    return null;
  }

  // Confirm password validation
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirm password is required';
    }

    if (value != newPasswordController.text) {
      return 'Passwords do not match';
    }

    return null;
  }

  // Check password strength
  bool get isPasswordStrong {
    final password = newPasswordController.text;
    if (password.length < 8) return false;

    // At least one uppercase
    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    // At least one lowercase
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    // At least one digit
    bool hasDigits = password.contains(RegExp(r'[0-9]'));
    // At least one special character
    bool hasSpecialCharacters = password.contains(
      RegExp(r'[!@#$%^&*(),.?":{}|<>]'),
    );

    return hasUppercase && hasLowercase && hasDigits && hasSpecialCharacters;
  }

  // Password strength level
  PasswordStrength get passwordStrength {
    final password = newPasswordController.text;
    if (password.isEmpty) return PasswordStrength.none;
    if (password.length < 6) return PasswordStrength.weak;
    if (password.length < 8) return PasswordStrength.fair;
    if (isPasswordStrong) return PasswordStrength.strong;
    return PasswordStrength.good;
  }

  // Password strength color
  Color get passwordStrengthColor {
    switch (passwordStrength) {
      case PasswordStrength.none:
        return Colors.grey;
      case PasswordStrength.weak:
        return Colors.red;
      case PasswordStrength.fair:
        return Colors.orange;
      case PasswordStrength.good:
        return Colors.blue;
      case PasswordStrength.strong:
        return Colors.green;
    }
  }

  // Password strength text
  String get passwordStrengthText {
    switch (passwordStrength) {
      case PasswordStrength.none:
        return '';
      case PasswordStrength.weak:
        return 'Weak';
      case PasswordStrength.fair:
        return 'Fair';
      case PasswordStrength.good:
        return 'Good';
      case PasswordStrength.strong:
        return 'Strong';
    }
  }

  // Reset password with API call
  // Reset password with API call
  Future<bool> resetPassword(BuildContext context) async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    setLoading(true);

    try {
      print("Reset Password Api Calling........");
      final url = Uri.parse(
        AppApiUrl.createNewForgotPassword,
      ); // <-- Replace with your API URL
      final String raw = await AppLocalStorage.getUserData();
      final dynamic userData = raw.isNotEmpty ? jsonDecode(raw) : {};
      final String userId =
          userData['userDataArray']?['user_id']?.toString() ?? '';
      final body = {"user_id": userId, "password": newPasswordController.text};

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );
      print("Response : $response");
      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        print("Status Code : ${response.statusCode}");
        if (responseData["success"] == true) {
          print("Success : $responseData");
          setPasswordReset(true);
          AppSnackbar.showSuccess(context, message: responseData['msg'][0]);
          setLoading(false);

          // Navigate to login screen
          Navigator.pushReplacementNamed(context, AppRoutes.login);
          return true;
        } else {
          print("True : $responseData");
          AppSnackbar.showSuccess(context, message: responseData['msg'][0]);
          setLoading(false);
          return false;
        }
      } else {
        AppSnackbar.showSuccess(context, message: responseData['msg'][0]);
        setLoading(false);
        return false;
      }
    } catch (e) {
      AppSnackbar.showSuccess(context, message: "Failed : $e");
      setLoading(false);
      return false;
    }
  }

  // Reset form
  void resetForm() {
    newPasswordController.clear();
    confirmPasswordController.clear();
    _isPasswordVisible = false;
    _isConfirmPasswordVisible = false;
    _isPasswordReset = false;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}

enum PasswordStrength { none, weak, fair, good, strong }
