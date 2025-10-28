import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_routes.dart';

class AppLocalStorage {
  //-------------------------- User Token --------------------------
  static Future<void> setUserToken(String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('token', token);
  }

  //-------------------------- User Data --------------------------
  static Future<void> setUserData(String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('user_data', value);
  }

  //-------------------------- User Subscription Status --------------------------
  static Future<void> setUserSubscriptionStatus(int isSubscribed) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setInt('subscription_status', isSubscribed);
  }

  //-------------------------- User Subscription Details --------------------------
  static Future<void> setUserSubscriptionDetails(
    String subscriptionDetails,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('subscription_details', subscriptionDetails);
  }

  //-------------------------- User Product Limit --------------------------
  static Future<void> setUserProductLimit(String productLimit) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('product_limit', productLimit);
  }

  //-------------------------- Get User Token --------------------------
  static Future<String> getUserToken() async {
    print('getUserToken');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print('token: ${prefs.getString('token')}');

    return prefs.getString('token') ?? '';
  }

  //-------------------------- Get User Data --------------------------
  static Future<String> getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_data') ?? '';
  }

  //-------------------------- Get User Subscription Status --------------------------
  static Future<int> getUserSubscriptionStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('subscription_status') ?? 0;
  }

  //-------------------------- Get User Subscription Details --------------------------
  static Future<String> getUserSubscriptionDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('subscription_details') ?? '';
  }

  //-------------------------- Get User Product Limit --------------------------
  static Future<String> getUserProductLimit() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('product_limit') ?? '';
  }

  //-------------------------- Remove User Subscription Status --------------------------
  static Future<void> removeUserSubscriptionStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('subscription_status');
  }

  //-------------------------- Remove User Subscription Details --------------------------
  static Future<void> removeUserSubscriptionDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('subscription_details');
  }

  //-------------------------- Remove User Product Limit --------------------------
  static Future<void> removeUserProductLimit() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('product_limit');
  }

  //-------------------------- Remove User Token --------------------------
  static Future<void> removeUserToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('token');
  }

  //-------------------------- Remove User Data --------------------------
  static Future<void> removeUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('user_data');
  }

  // Logout method
  static Future<void> logout(BuildContext context) async {
    try {
      // Clear stored data
      await removeUserToken();
      await removeUserData();
      await removeUserSubscriptionStatus();
      await removeUserSubscriptionDetails();
      await removeUserProductLimit();
      // Navigate to login screen
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.login,
          (route) => false,
        );
      }
    } catch (e) {
      print('Error during logout: $e');
    }
  }
}
