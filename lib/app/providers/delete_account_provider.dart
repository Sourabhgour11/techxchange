import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../utilities/app_api_url.dart';
import '../utilities/app_localstorage.dart';
import '../utilities/app_snackbar.dart';

class DeleteAccountProvider extends ChangeNotifier {
  // State variables
  bool _isLoading = false;
  bool _isConfirmed = false;
  bool _isTypingConfirmed = false;
  String? _errorMessage;
  String? _successMessage;
  final TextEditingController _confirmationController = TextEditingController();

  // Getters
  bool get isLoading => _isLoading;
  bool get isConfirmed => _isConfirmed;
  bool get isTypingConfirmed => _isTypingConfirmed;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  TextEditingController get confirmationController => _confirmationController;

  // Check if account can be deleted (both checkboxes checked and typing confirmed)
  bool get canDeleteAccount => _isConfirmed && _isTypingConfirmed;

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set confirmation checkbox
  void setConfirmed(bool confirmed) {
    _isConfirmed = confirmed;
    notifyListeners();
  }

  // Set typing confirmation
  void setTypingConfirmed(bool confirmed) {
    _isTypingConfirmed = confirmed;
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

  // Check typing confirmation
  void checkTypingConfirmation(String text) {
    _isTypingConfirmed = text.trim().toUpperCase() == 'DELETE';
    notifyListeners();
  }

  // Delete account method with API call
  Future<bool> deleteAccount(BuildContext context) async {
    if (!canDeleteAccount) return false;

    setLoading(true);
    clearError();

    try {
      print("Delete Account Api Calling........");
      final userData = await AppLocalStorage.getUserData();
      final userId = jsonDecode(userData)['userDataArray']['user_id'];

      final url = Uri.parse(
        AppApiUrl.deleteAccount,
      ); // Replace with your API endpoint
      final token = await AppLocalStorage.getUserToken();
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "user_id": userId,
          "reason": _confirmationController.text,
        }),
      );

      if (response.statusCode == 200) {
        print("Delete Account Api ResponseCode: ${response.statusCode}");
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          AppSnackbar.showSuccess(
            context,
            message: data['msg'][0] ?? 'Account deleted successfully',
          );
          setLoading(false);
          return true;
        } else {
          AppSnackbar.showError(
            context,
            message: data['msg'] ?? 'Failed to delete account',
          );
          setLoading(false);
          return false;
        }
      } else {
        print("Delete Account Api ResponseCode: ${response.statusCode}");
        final data = jsonDecode(response.body);
        AppSnackbar.showError(
          context,
          message: data['msg'][0] ?? 'Server error: ${response.statusCode}',
        );
        setLoading(false);
        return false;
      }
    } catch (e) {
      print("Delete Account Api Error: $e");
      setError(e.toString());
      setLoading(false);
      return false;
    }
  }

  // Reset form
  void resetForm() {
    _isConfirmed = false;
    _isTypingConfirmed = false;
    _confirmationController.clear();
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _confirmationController.dispose();
    super.dispose();
  }
}
