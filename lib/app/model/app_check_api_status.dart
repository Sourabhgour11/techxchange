import 'package:flutter/material.dart';

class ApiHelper {
  /// Check API response status code and return a message
  static String checkStatusCode(int statusCode) {
    if (statusCode >= 200 && statusCode < 300) {
      return "Success";
    } else if (statusCode == 400) {
      return "Bad Request";
    } else if (statusCode == 401) {
      return "Unauthorized";
    } else if (statusCode == 403) {
      return "Forbidden";
    } else if (statusCode == 404) {
      return "Not Found";
    } else if (statusCode >= 500) {
      return "Server Error";
    } else {
      return "Unknown Error";
    }
  }

  /// Show a simple Snackbar with the API status message
  static void showStatusMessage(BuildContext context, int statusCode) {
    final message = checkStatusCode(statusCode);
    final color = (statusCode >= 200 && statusCode < 300)
        ? Colors.green
        : Colors.red;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }
}
