import 'dart:convert';
import 'package:TechXChange/app/utilities/app_api_url.dart';
import 'package:TechXChange/app/utilities/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../utilities/app_constants.dart';
import '../utilities/app_localstorage.dart';
import '../utilities/app_routes.dart';

class SubscriptionProvider extends ChangeNotifier {
  String? _selectedPlan;
  String? _currentSubscription;
  DateTime? _subscriptionStartDate;
  DateTime? _subscriptionEndDate;
  bool _isSubscriptionActive = false;
  bool _isLoading = false; // For loader state
  String? _errorMessage;
  dynamic subscriptionData = [];
  Map<String, dynamic>?
  _currentSubscriptionEntry; // holds API subscription_arr[0]
  String subscriptionId = '';
  List<Map<String, dynamic>> _availableSubscriptions = [];

  // New fields for subscription limits
  int _productLimit = 0;
  int _unlimitedProducts = 0;
  int _imageLimit = 0;
  int _unlimitedImages = 0;
  int _searchLimit = 0;
  int _unlimitedSearchLimit = 0;

  final List<Map<String, dynamic>> _additionalFeatures = [
    // your additional features here ...
  ];

  // Getters
  String? get selectedPlan => _selectedPlan;
  String? get currentSubscription => _currentSubscription;
  DateTime? get subscriptionStartDate => _subscriptionStartDate;
  DateTime? get subscriptionEndDate => _subscriptionEndDate;
  bool get isSubscriptionActive => _isSubscriptionActive;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get currentSubscriptionEntry =>
      _currentSubscriptionEntry;
  List<Map<String, dynamic>> get availableSubscriptions =>
      _availableSubscriptions;

  // Usage statistics
  Map<String, dynamic> _usageStats = {};
  Map<String, dynamic> get usageStats => _usageStats;

  // Subscription history (filtered from get_my_subscription API)
  List<Map<String, dynamic>> _subscriptionHistory = [];
  List<Map<String, dynamic>> get subscriptionHistory => _subscriptionHistory;

  List<Map<String, dynamic>> get subscriptionPlans => subscriptionPlans;
  List<Map<String, dynamic>> get additionalFeatures => _additionalFeatures;

  // Getters for subscription limits
  int get productLimit => _productLimit;
  int get unlimitedProducts => _unlimitedProducts;
  int get imageLimit => _imageLimit;
  int get unlimitedImages => _unlimitedImages;
  int get searchLimit => _searchLimit;
  int get unlimitedSearchLimit => _unlimitedSearchLimit;

  // ---------------------------------------------------------- Get User Current Subscription ----------------------------------
  Future<void> myCurrentSubscription(context) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String raw = await AppLocalStorage.getUserData();
      final token = AppLocalStorage.getUserToken();
      final dynamic userData = raw.isNotEmpty ? jsonDecode(raw) : {};
      final String userId =
          userData['userDataArray']?['user_id']?.toString() ?? '';
      if (userId.isEmpty) {
        _isLoading = false;
        notifyListeners();
        return;
      }
      print("Get Current Subscription Api Calling .......");
      final response = await http.get(
        Uri.parse(
          '${AppApiUrl.getCurrentSubscription}?user_id=$userId',
        ), // Change API URL
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer$token", // If required
        },
      );
      print("Status Code : ${response.statusCode} ");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          print("Data : $data");
          final arr = data['subscription_arr'];
          if (arr != null && arr is List && arr.isNotEmpty && arr != "NA") {
            // Filter for current active subscription (status = 0)
            final activeSubscriptions = arr.where((sub) {
              final status =
                  int.tryParse(sub['status']?.toString() ?? '-1') ?? -1;
              return status == 0; // Active subscription
            }).toList();

            // Filter for subscription history (status != 0)
            _subscriptionHistory = arr
                .where((sub) {
                  final status =
                      int.tryParse(sub['status']?.toString() ?? '-1') ?? -1;
                  return status != 0; // Expired (1) or Cancelled (2)
                })
                .map((sub) => Map<String, dynamic>.from(sub))
                .toList();

            print(
              "Subscription history loaded: ${_subscriptionHistory.length} items",
            );

            if (activeSubscriptions.isNotEmpty) {
              final first = Map<String, dynamic>.from(
                activeSubscriptions.first,
              );
              print("Subscription Array : $first");
              subscriptionId = first['user_subscription_id'].toString();
              print("Subscription Id : $subscriptionId");
              // Some APIs return 'NA' as string for empty; guard against it
              final isNA = first.values.any(
                (v) => v?.toString().toUpperCase() == 'NA',
              );
              if (!isNA) {
                _currentSubscriptionEntry = first;
                _currentSubscription = first['plan_name']?.toString();
                _selectedPlan = first['plan_name']?.toString();
                _isSubscriptionActive = true;

                // Update subscription limits from current subscription data
                _updateSubscriptionLimits(first);

                // Store subscription details in localStorage
                await AppLocalStorage.setUserSubscriptionDetails(
                  jsonEncode(first),
                );
              }
            } else {
              print("No Active Subscription");
              Navigator.pushReplacementNamed(context, AppRoutes.subscription);
            }
          } else {
            print("No Subscription");
            Navigator.pushReplacementNamed(context, AppRoutes.subscription);
          }
        } else {
          _errorMessage = "${data['msg']}";
        }
      } else {
        _errorMessage = "Failed to fetch subscription: ${response.statusCode}";
      }
    } catch (e) {
      print("Exception $e");
      _errorMessage = "Something went wrong: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  // ---------------------------------------------------------- Get All Subscriptions ------------------------------------------
  Future<void> fetchAvailableSubscriptions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    print("All Subscription Api Calling...............");
    try {
      Uri url = Uri.parse(AppApiUrl.getSubscription);
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      print("Url :- $url");
      print("Api Status Code : ${response.statusCode}");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print("Api Response : $data");
        if (data['success'] == true) {
          final dynamic arr = data['subscription_arr'];
          if (arr is List) {
            _availableSubscriptions = arr
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
          } else {
            _availableSubscriptions = [];
          }
        } else {
          _errorMessage = (data['msg']?.toString() ?? 'Failed to load plans');
        }
      } else {
        _errorMessage = 'Failed to load plans: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Something went wrong: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  //  ----------------------------------------------------------- Add Subscription --------------------------------------------
  Future<bool> addSubscription({
    required String planName,
    required String type,
    required String days,
    required String amount,
    required String paymentStatus,
    required String paymentType,
    required String productLimit,
    required String unlimitedProducts,
    required String imageLimit,
    required String unlimitedImages,
    required String searchLimit,
    required String unlimitedSearchLimit,
    required BuildContext context,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String raw = await AppLocalStorage.getUserData();
      final token = await AppLocalStorage.getUserToken();
      final dynamic userData = raw.isNotEmpty ? jsonDecode(raw) : {};
      final String userId =
          userData['userDataArray']?['user_id']?.toString() ?? '';

      if (userId.isEmpty) {
        _errorMessage = "User ID not found";
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Clean the type label by removing "Plan" from it
      final cleanedType = type.replaceAll(' Plan', '').trim();

      print("Add Subscription API Calling...");
      print(
        "Payload: plan_name=$planName, type=$cleanedType, days=$days, amount=$amount, payment_status=$paymentStatus, payment_type=$paymentType, product_limit=$productLimit, unlimited_products=$unlimitedProducts, image_limit=$imageLimit, unlimited_images=$unlimitedImages, search_limit=$searchLimit, unlimited_search_limit=$unlimitedSearchLimit",
      );

      final response = await http.post(
        Uri.parse(AppApiUrl.addSubscription),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'user_id': userId,
          'plan_name': planName,
          'type': cleanedType,
          'days': days,
          'amount': amount,
          'payment_status': paymentStatus,
          'payment_type': paymentType,
          'product_limit': productLimit,
          'unlimited_products': unlimitedProducts,
          'image_limit': imageLimit,
          'unlimited_images': unlimitedImages,
          'search_limit': searchLimit,
          'unlimited_search_limit': unlimitedSearchLimit,
        }),
      );

      print("Add Subscription Status Code: ${response.statusCode}");
      print("Add Subscription Response: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          print("Subscription added successfully");

          await AppLocalStorage.setUserSubscriptionDetails(
            jsonEncode(data['subscription']),
          );

          await AppLocalStorage.setUserProductLimit(
            data['product_count'].toString(),
          );

          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _errorMessage =
              data['msg']?.toString() ?? 'Failed to add subscription';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage = "Failed to add subscription: ${response.statusCode}";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print("Add Subscription Exception: $e");
      _errorMessage = "Something went wrong: $e";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  //  ----------------------------------------------------------- Cancel Subscription --------------------------------------------
  Future<void> cancelSubscription(context) async {
    try {
      final String raw = await AppLocalStorage.getUserData();
      final dynamic userData = raw.isNotEmpty ? jsonDecode(raw) : {};
      final String userId =
          userData['userDataArray']?['user_id']?.toString() ?? '';
      if (userId.isEmpty) {
        _isLoading = false;
        notifyListeners();
        return;
      }
      print("Cancel Subscription Api Calling .......");
      Uri url = Uri.parse(AppApiUrl.cancleSubscription);

      final response = await http.post(
        url,
        body: {'user_id': userId, 'user_subscription_id': subscriptionId},
      );

      print("Response Status : ${response.statusCode}");
      print("Response Body : ${response.body}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          AppSnackbar.showSuccess(context, message: data['msg'][0]);
          AppConstants.isSubscribed = 0;
          // Clear subscription details from storage
          await clearSubscriptionDetailsFromStorage();
          await AppLocalStorage.removeUserSubscriptionDetails();
          await AppLocalStorage.removeUserSubscriptionStatus();

          // Refresh current subscription
          await myCurrentSubscription(context);
        } else {
          AppSnackbar.showError(
            context,
            message: (data['msg'][0]?.toString() ?? 'Failed to cancel'),
          );
        }
      } else {
        AppSnackbar.showError(
          context,
          message: 'Cancel failed: ${response.statusCode}',
        );
      }
    } catch (e) {
      AppSnackbar.showInfo(context, message: "Error :- $e");
    }
  }

  // Cancel subscription

  // ---------------------------------------------------------- Get User Usage Statistics ----------------------------------
  Future<void> fetchUsageStats() async {
    try {
      final String raw = await AppLocalStorage.getUserData();
      final token = await AppLocalStorage.getUserToken();
      final dynamic userData = raw.isNotEmpty ? jsonDecode(raw) : {};
      final String userId =
          userData['userDataArray']?['user_id']?.toString() ?? '';

      if (userId.isEmpty) {
        _usageStats = {
          'products_uploaded': 0,
          'images_uploaded': 0,
          'searches_performed': 0,
        };
        notifyListeners();
        return;
      }

      print("Fetching usage stats for user: $userId");

      // Get products count
      final productsResponse = await http.get(
        Uri.parse('${AppApiUrl.getMyProduct}?user_id=$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      int productsCount = 0;
      int imagesCount = 0;

      if (productsResponse.statusCode == 200) {
        final productsData = jsonDecode(productsResponse.body);
        if (productsData['success'] == true &&
            productsData['product_arr'] is List) {
          final products = productsData['product_arr'] as List;
          productsCount = products.length;

          // Count total images across all products
          for (var product in products) {
            if (product['images'] is List) {
              imagesCount += (product['images'] as List).length;
            } else if (product['raw'] != null &&
                product['raw']['images'] is List) {
              imagesCount += (product['raw']['images'] as List).length;
            }
          }
        }
      }

      // For now, we'll use mock data for searches since there's no specific API
      // You can replace this with actual search count API when available
      int searchesCount = 0; // This would come from a search tracking API

      _usageStats = {
        'products_uploaded': productsCount,
        'images_uploaded': imagesCount,
        'searches_performed': searchesCount,
      };

      print("Usage stats: $_usageStats");
      notifyListeners();
    } catch (e) {
      print("Error fetching usage stats: $e");
      _usageStats = {
        'products_uploaded': 0,
        'images_uploaded': 0,
        'searches_performed': 0,
      };
      notifyListeners();
    }
  }

  // ---------------------------------------------------------- Refresh Subscription History ----------------------------------
  Future<void> refreshSubscriptionHistory(BuildContext context) async {
    // This method can be called to refresh the subscription history
    // It will re-fetch the current subscription which also populates history
    await myCurrentSubscription(context);
  }

  // ---------------------------------------------------------- Update Subscription Limits ----------------------------------
  void _updateSubscriptionLimits(Map<String, dynamic> subscriptionData) {
    _productLimit =
        int.tryParse(subscriptionData['product_limit']?.toString() ?? '0') ?? 0;
    _unlimitedProducts =
        int.tryParse(
          subscriptionData['unlimited_products']?.toString() ?? '0',
        ) ??
        0;
    _imageLimit =
        int.tryParse(subscriptionData['image_limit']?.toString() ?? '0') ?? 0;
    _unlimitedImages =
        int.tryParse(subscriptionData['unlimited_images']?.toString() ?? '0') ??
        0;
    _searchLimit =
        int.tryParse(subscriptionData['search_limit']?.toString() ?? '0') ?? 0;
    _unlimitedSearchLimit =
        int.tryParse(
          subscriptionData['unlimited_search_limit']?.toString() ?? '0',
        ) ??
        0;

    print("Updated subscription limits:");
    print(
      "Product Limit: $_productLimit, Unlimited Products: $_unlimitedProducts",
    );
    print("Image Limit: $_imageLimit, Unlimited Images: $_unlimitedImages");
    print(
      "Search Limit: $_searchLimit, Unlimited Search Limit: $_unlimitedSearchLimit",
    );
  }

  // ---------------------------------------------------------- Get Subscription Details by Plan Name ----------------------------------
  Map<String, dynamic>? getSubscriptionDetailsByPlanName(String planName) {
    try {
      return _availableSubscriptions.firstWhere(
        (subscription) => subscription['plan_name']?.toString() == planName,
      );
    } catch (e) {
      print("Subscription plan '$planName' not found: $e");
      return null;
    }
  }

  // ---------------------------------------------------------- Get Subscription Limits by Plan Name ----------------------------------
  Map<String, int> getSubscriptionLimitsByPlanName(String planName) {
    final subscription = getSubscriptionDetailsByPlanName(planName);
    if (subscription != null) {
      return {
        'product_limit':
            int.tryParse(subscription['product_limit']?.toString() ?? '0') ?? 0,
        'unlimited_products':
            int.tryParse(
              subscription['unlimited_products']?.toString() ?? '0',
            ) ??
            0,
        'image_limit':
            int.tryParse(subscription['image_limit']?.toString() ?? '0') ?? 0,
        'unlimited_images':
            int.tryParse(subscription['unlimited_images']?.toString() ?? '0') ??
            0,
        'search_limit':
            int.tryParse(subscription['search_limit']?.toString() ?? '0') ?? 0,
        'unlimited_search_limit':
            int.tryParse(
              subscription['unlimited_search_limit']?.toString() ?? '0',
            ) ??
            0,
      };
    }
    return {
      'product_limit': 0,
      'unlimited_products': 0,
      'image_limit': 0,
      'unlimited_images': 0,
      'search_limit': 0,
      'unlimited_search_limit': 0,
    };
  }

  // ---------------------------------------------------------- Load Subscription Details from LocalStorage ----------------------------------
  Future<void> loadSubscriptionDetailsFromStorage() async {
    try {
      final String subscriptionDetailsJson =
          await AppLocalStorage.getUserSubscriptionDetails();
      if (subscriptionDetailsJson.isNotEmpty) {
        final Map<String, dynamic> subscriptionDetails = jsonDecode(
          subscriptionDetailsJson,
        );
        _currentSubscriptionEntry = subscriptionDetails;
        _currentSubscription = subscriptionDetails['plan_name']?.toString();
        _selectedPlan = subscriptionDetails['plan_name']?.toString();
        _isSubscriptionActive = true;
        _updateSubscriptionLimits(subscriptionDetails);
        print("Loaded subscription details from storage: $subscriptionDetails");
      }
    } catch (e) {
      print("Error loading subscription details from storage: $e");
    }
  }

  // ---------------------------------------------------------- Clear Subscription Details from LocalStorage ----------------------------------
  Future<void> clearSubscriptionDetailsFromStorage() async {
    try {
      await AppLocalStorage.removeUserSubscriptionDetails();
      _currentSubscriptionEntry = null;
      _currentSubscription = null;
      _selectedPlan = null;
      _isSubscriptionActive = false;
      _productLimit = 0;
      _unlimitedProducts = 0;
      _imageLimit = 0;
      _unlimitedImages = 0;
      _searchLimit = 0;
      _unlimitedSearchLimit = 0;
      notifyListeners();
      print("Cleared subscription details from storage");
    } catch (e) {
      print("Error clearing subscription details from storage: $e");
    }
  }
}
