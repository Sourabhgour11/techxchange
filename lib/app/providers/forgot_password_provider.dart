import 'dart:convert';
import 'package:TechXChange/app/providers/forgot_otp_provider.dart';
import 'package:TechXChange/app/screens/forgot%20otp/forgot_otp_verification_screen.dart';
import 'package:TechXChange/app/utilities/app_localstorage.dart';
import 'package:TechXChange/app/utilities/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../utilities/app_api_url.dart'; // Your API URL file

class ForgotPasswordProvider extends ChangeNotifier {
  // Form controller
  final TextEditingController emailController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // State variables
  bool _isLoading = false;
  bool _isEmailSent = false;
  String? _successMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isEmailSent => _isEmailSent;
  String? get successMessage => _successMessage;

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Email validation
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email address is required.';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  // Call forgot password API
  Future<bool> sendResetLink(BuildContext context) async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    setLoading(true);

    try {
      print("Forgot Password Api Calling................");
      final response = await http.post(
        Uri.parse(AppApiUrl.forgotPassword), // Add your API URL
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": emailController.text.trim()}),
      );
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        print("Response : ${response.statusCode}");
        if (data["success"] == true) {
          final responseData = jsonDecode(response.body);
          print("Data:- $responseData");
          // Store user data if needed
          await AppLocalStorage.setUserData(jsonEncode(responseData));
          setLoading(false);
          if (context.mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ChangeNotifierProvider(
                  create: (context) =>
                      ForgotOtpProvider()
                        ..setEmailAndType(emailController.text.trim(), 'email'),
                  child: const ForgotOtpVerificationScreen(
                    email: '',
                    otpType: 'email',
                  ),
                ),
              ),
            );
          }
          AppSnackbar.showSuccess(context, message: data['msg'][0]);
          return true;
        } else {
          setLoading(false);
          AppSnackbar.showError(context, message: data['msg'][0]);
          return false;
        }
      } else {
        AppSnackbar.showError(context, message: data['msg'][0]);
        setLoading(false);
        return false;
      }
    } catch (e) {
      AppSnackbar.showError(context, message: e.toString());
      setLoading(false);
      return false;
    }
  }

  // Reset form
  void resetForm() {
    emailController.clear();
    _isEmailSent = false;
    _successMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }
}
