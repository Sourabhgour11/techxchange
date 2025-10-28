import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utilities/app_api_url.dart';
import '../utilities/app_localstorage.dart';
import '../model/app_check_api_status.dart';
import '../utilities/app_routes.dart';
import '../utilities/app_snackbar.dart';

class ContactUsProvider extends ChangeNotifier {
  // Controllers
  final TextEditingController messageController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // State variables
  bool _isLoading = false;
  String? _successMessage;
  String _userName = '';
  String _userEmail = '';

  // Getters
  bool get isLoading => _isLoading;
  String? get successMessage => _successMessage;
  String get userName => _userName;
  String get userEmail => _userEmail;

  // Set user data
  void setUserData(String name, String email) {
    print("setUserData called - Name: $name, Email: $email");
    _userName = name;
    _userEmail = email;
    print(
      "setUserData completed - _userName: $_userName, _userEmail: $_userEmail",
    );
    notifyListeners();
  }

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set success message
  void setSuccess(String success) {
    _successMessage = success;

    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }

  void clearMessages() {
    _successMessage = null;
    notifyListeners();
  }

  // Validation methods

  String? validateMessage(String? value) {
    if (value == null || value.isEmpty) {
      return 'Message is required';
    }

    return null;
  }

  // Submit contact form
  Future<bool> submitContactForm(BuildContext context) async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    setLoading(true);
    clearMessages();

    try {
      print('User Data Api Calling...........');
      final userData = await AppLocalStorage.getUserData();
      print('userData 98 : $userData');
      final userDetails = jsonDecode(userData);
      print('userData 100 : $userDetails');
      final userId = userDetails['userDataArray']['user_id']?.toString() ?? '';
      final token = await AppLocalStorage.getUserToken();

      if (userId.isEmpty) {
        AppSnackbar.showError(
          context,
          message: 'User ID not found. Please login again.',
        );
        setLoading(false);
        return false;
      }

      // Prepare contact form data
      final contactData = {
        'user_id': userId,
        'name': _userName,
        'email': _userEmail,
        'message': messageController.text.trim(),
      };

      print("Contact Us API Calling with data: $contactData");
      print("Provider user data - Name: $_userName, Email: $_userEmail");

      // Make API call
      final response = await http.post(
        Uri.parse(AppApiUrl.contactUs),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(contactData),
      );

      print("Contact Us API Status Code: ${response.statusCode}");
      print("Contact Us API Response: ${response.body}");

      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.home,
            (route) => false,
          );
          AppSnackbar.showSuccess(context, message: responseData['msg'][0]);
          setLoading(false);

          clearMessages();

          return true;
        } else {
          AppSnackbar.showError(context, message: responseData['msg'][0]);
          setLoading(false);
          return false;
        }
      } else {
        print("Contact Us API Error: ${response.body}");
        AppSnackbar.showError(context, message: response.body);
        setLoading(false);
        return false;
      }
    } catch (e) {
      print("Contact Us API Error: $e");
      AppSnackbar.showError(
        context,
        message: 'Network error. Please check your connection and try again.',
      );
      setLoading(false);
      return false;
    }
  }

  // Clear form
  void clearForm() {
    messageController.clear();
    clearMessages();
    notifyListeners();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }
}
