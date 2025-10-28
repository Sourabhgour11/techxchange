import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utilities/app_api_url.dart';
import '../utilities/app_localstorage.dart';
import '../utilities/app_routes.dart';
import '../utilities/app_snackbar.dart';

class ChangePasswordProvider extends ChangeNotifier {
  // Controllers
  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // State variables
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _successMessage;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  // Getters
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get obscureCurrentPassword => _obscureCurrentPassword;
  bool get obscureNewPassword => _obscureNewPassword;
  bool get obscureConfirmPassword => _obscureConfirmPassword;

  // Toggle password visibility
  void toggleCurrentPasswordVisibility() {
    _obscureCurrentPassword = !_obscureCurrentPassword;
    notifyListeners();
  }

  void toggleNewPasswordVisibility() {
    _obscureNewPassword = !_obscureNewPassword;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _obscureConfirmPassword = !_obscureConfirmPassword;
    notifyListeners();
  }

  // Validation methods
  String? validateCurrentPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Current password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  String? validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'New password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (value == currentPasswordController.text) {
      return 'New password must be different from current password';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your new password';
    }
    if (value != newPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set saving state
  void setSaving(bool saving) {
    _isSaving = saving;
    notifyListeners();
  }

  // Set error message
  void setError(String error) {
    _errorMessage = error;
    _successMessage = null;
    notifyListeners();
  }

  // Set success message
  void setSuccess(String success) {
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

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  // Change password API integration
  Future<bool> changePassword(BuildContext context) async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    setSaving(true);
    clearMessages();

    try {
      final url = Uri.parse(AppApiUrl.changePassword);
      final String raw = await AppLocalStorage.getUserData();
      final dynamic userData = raw.isNotEmpty ? jsonDecode(raw) : {};
      final String userId =
          userData['userDataArray']?['user_id']?.toString() ?? '';

      final String token = await AppLocalStorage.getUserToken();
      final body = {
        "user_id": userId,
        "old_password": currentPasswordController.text,
        "new_password": newPasswordController.text,
      };

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Response : $response");
        print("Data : $data");
        if (data['success'] == true) {
          print("Success : $data");
          AppSnackbar.showSuccess(
            context,
            message: data['msg'][0] ?? "Password changed successfully!",
          );
          setSaving(false);

          if (context.mounted) {
            Navigator.pushReplacementNamed(context, AppRoutes.login);
          }
          return true;
        } else {
          print("Error : ${data['msg']}");
          AppSnackbar.showError(
            context,
            message: data['msg'][0] ?? "Failed to change password.",
          );
          setSaving(false);
          return false;
        }
      } else {
        final data = jsonDecode(response.body);
        print("Server error: ${response.statusCode}");
        AppSnackbar.showError(
          context,
          message: data['msg'] ?? "Server error: ${response.statusCode}",
        );
        setSaving(false);
        return false;
      }
    } catch (e) {
      print("Error : $e");
      AppSnackbar.showError(
        context,
        message: "Something went wrong. Please try again.",
      );
      setSaving(false);
      return false;
    }
  }

  // Clear form
  void clearForm() {
    currentPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
    clearMessages();
    notifyListeners();
  }

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
