import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../utilities/app_api_url.dart';
import '../utilities/app_localstorage.dart';

class ProfileProvider extends ChangeNotifier {
  bool _isLoading = false;
  Map<String, dynamic> _userStats = {};
  List<Map<String, dynamic>> _allContent = [];
  String _aboutUsUrl = '';
  String _privacyPolicyUrl = '';
  String _termsAndConditionsUrl = '';
  String _contactUsUrl = '';
  String _shareAppUrl = '';

  // Getters
  bool get isLoading => _isLoading;
  Map<String, dynamic> get userStats => _userStats;
  List<Map<String, dynamic>> get allContent => _allContent;
  String get aboutUsUrl => _aboutUsUrl;
  String get privacyPolicyUrl => _privacyPolicyUrl;
  String get termsAndConditionsUrl => _termsAndConditionsUrl;
  String get contactUsUrl => _contactUsUrl;
  String get shareAppUrl => _shareAppUrl;
  ProfileProvider() {
    _loadUserStats();
    getAllContent();
  }

  // Load user statistics (mock data)
  void _loadUserStats() {
    _userStats = {
      'products': 25,
      'sales': 142,
      'revenue': 12500.0,
      'customers': 89,
    };
    notifyListeners();
  }

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Update user stats
  void updateStats(Map<String, dynamic> newStats) {
    _userStats = newStats;
    notifyListeners();
  }

  // Refresh profile data
  Future<void> refreshProfile() async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 1));
    _loadUserStats();
    setLoading(false);
  }

  // ---------------------------------------------------------- Get All Content ----------------------------------
  Future<void> getAllContent() async {
    setLoading(true);
    try {
      final token = await AppLocalStorage.getUserToken();
      print("Get All Content Api Calling...........");
      final response = await http.get(
        Uri.parse(AppApiUrl.getAllContent),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      print("Status Code : ${response.statusCode}");
      print("Response : ${response.body}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Data : $data");
        if (data['success'] == true) {
          final List<dynamic> content = data['content_arr'] ?? [];
          _allContent = content
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
          print("All Content : $_allContent");
          if (content.isNotEmpty) {
            for (var item in content) {
              print("Item : $item");
              if (item['content_type'] == 0) {
                _aboutUsUrl = item['content_url'] ?? '';
              }
              if (item['content_type'] == 1) {
                _privacyPolicyUrl = item['content_url'] ?? '';
              }
              if (item['content_type'] == 2) {
                _termsAndConditionsUrl = item['content_url'] ?? '';
              }
              if (item['content_type'] == 6) {
                _contactUsUrl = item['content_url'] ?? '';
              }
              if (item['content_type'] == 4) {
                _shareAppUrl = item['content'] ?? '';
              }
            }
          }
          print("About Us Url : $_aboutUsUrl");
          print("Privacy Policy Url : $_privacyPolicyUrl");
          print("Terms And Conditions Url : $_termsAndConditionsUrl");
          print("Contact Us Url : $_contactUsUrl");
          print("Share App Url : $_shareAppUrl");
        }
      } else {
        print("Failed to fetch content: ${response.statusCode}");
      }
    } catch (e) {
      print("Error : $e");
      setLoading(false);
    }
    _loadUserStats();
    setLoading(false);
  }
}
