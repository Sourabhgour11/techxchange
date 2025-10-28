import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../utilities/app_routes.dart';
import '../utilities/app_constants.dart';
import '../utilities/app_api_url.dart';
import '../utilities/app_localstorage.dart';
import '../model/app_check_api_status.dart';
import '../utilities/app_snackbar.dart';

class LoginProvider extends ChangeNotifier {
  // Form controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // State variables
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _rememberMe = false;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isPasswordVisible => _isPasswordVisible;
  bool get rememberMe => _rememberMe;
  String? get errorMessage => _errorMessage;

  // Validation methods - All removed

  // Toggle password visibility
  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  // Toggle remember me
  void toggleRememberMe() {
    _rememberMe = !_rememberMe;
    notifyListeners();
  }

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Simple login method
  Future<bool> login(BuildContext context) async {
    // Validate form first
    if (!formKey.currentState!.validate()) {
      return false;
    }

    setLoading(true);
    clearError();

    try {
      // Prepare login data
      final loginData = {
        'email': emailController.text.trim(),
        'password': passwordController.text.trim(),
        'device_type': AppConstants.deviceType,
        'player_id': AppConstants.playerId,
      };

      // Make API call
      final response = await http.post(
        Uri.parse(AppApiUrl.login),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(loginData),
      );

      // Check if response is successful using AppCheckApiStatus
      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);
        print('Response data: $responseData');
        if (responseData['success'] == true) {
          print('Login successful');

          await AppLocalStorage.setUserData(jsonEncode(responseData));
          // Store the raw token string (do not JSON-encode it)
          final dynamic tokenValue = responseData['token'];
          await AppLocalStorage.setUserToken(tokenValue?.toString() ?? '');
          print('User token stored');

          setLoading(false);
          SharedPreferences preferences = await SharedPreferences.getInstance();
          preferences.setString('password', passwordController.text);
          await AppLocalStorage.setUserSubscriptionStatus(
            responseData['userDataArray']['subscription_status'] ?? 0,
          );
          print(
            'Subscription status Stored in local storage: ${responseData['userDataArray']['subscription_status']}',
          );
          AppConstants.isSubscribed =
              responseData['userDataArray']['subscription_status'] ?? 0;
          print(
            'Subscription status Stored in AppConstants: ${AppConstants.isSubscribed}',
          );

          if (AppConstants.isSubscribed == 1) {
            await AppLocalStorage.setUserSubscriptionDetails(
              jsonEncode(
                responseData['userDataArray']['user_subsciption_data'],
              ),
            );
          }
          var userAddedProductCount =
              responseData['userDataArray']['user_added_product_count'];

          print('User added product count: $userAddedProductCount');

          await AppLocalStorage.setUserProductLimit(
            userAddedProductCount.toString(),
          );
          print(
            'User added product count stored in local storage: ${jsonEncode(userAddedProductCount)}',
          );

          // Show success message
          AppSnackbar.showSuccess(
            context,
            message: 'Login successful!',
            title: 'Welcome',
          );

          // Navigate to Home screen directly on success
          if (context.mounted) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.home,
              (route) => false,
            );
          }

          return true;
        } else {
          print('Login failed 125');
          print('responseData 126: ${responseData['approve_status']}');
          String responseCode = responseData['approve_status'].toString();
          if (responseCode == "0") {
            setLoading(false);
            AppSnackbar.showError(
              context,
              message: "Your account is not approved by admin.",
            );
            return false;
          } else if (responseCode == "3") {
            setLoading(false);
            AppSnackbar.showError(
              context,
              message: "Your account is blocked by admin.",
            );
            return false;
          } else if (responseCode == "4") {
            setLoading(false);
            AppSnackbar.showError(
              context,
              message: "Your account is suspended by admin.",
            );
            return false;
          }
          setLoading(false);
          AppSnackbar.showError(context, message: "Invalid email or password.");
          return false;
        }

        // Store user data
      } else {
        print('Login failed 156: ${response.body}');
        setLoading(false);

        return false;
      }
    } catch (e) {
      print('Login failed 162: $e');
      setLoading(false);

      AppSnackbar.showError(
        context,
        message: 'Network error. Please check your connection.',
      );

      return false;
    }
  }

  // Forgot password method
  Future<void> forgotPassword(BuildContext context) async {
    if (context.mounted) {
      Navigator.pushNamed(context, AppRoutes.forgotPassword);
    }
  }

  // Clear form
  void clearForm() {
    emailController.clear();
    passwordController.clear();
    _rememberMe = false;
    _isPasswordVisible = false;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
