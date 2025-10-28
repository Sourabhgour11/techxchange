import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../utilities/app_localstorage.dart';
import '../screens/home/home_api.dart';

class HomeProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _recentProducts = [];
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _filteredProducts = []; // ✅ NEW
  List<Map<String, dynamic>> _banners = [];

  int _notificationCount = 0;
  bool _isLoading = false;
  bool _isSearching = false; // ✅ NEW

  // Search Controller
  final TextEditingController searchController =
      TextEditingController(); // ✅ NEW

  // Speech to Text
  late stt.SpeechToText _speech;
  bool _isListening = false;
  bool _speechAvailable = false;
  String _lastWords = '';

  // Getters
  List<Map<String, dynamic>> get recentProducts => _recentProducts;
  List<Map<String, dynamic>> get products =>
      _isSearching ? _filteredProducts : _products; // ✅ Search-aware
  List<Map<String, dynamic>> get banners => _banners;
  int get notificationCount => _notificationCount;
  bool get isLoading => _isLoading;
  bool get isListening => _isListening;
  bool get speechAvailable => _speechAvailable;
  String get lastWords => _lastWords;

  dynamic userDetails = [];
  dynamic subscriptionDetails = [];
  HomeProvider() {
    _speech = stt.SpeechToText();
    _loadUserDetails();
    fetchHomeData();
    initSpeech();
  }

  // ✅ SEARCH FUNCTIONALITY
  void searchProducts(String query) {
    print('query: $query');
    print('products: $_products');
    if (query.isEmpty) {
      _isSearching = false;
      _filteredProducts.clear();
    } else {
      _isSearching = true;
      _filteredProducts = _products
          .where(
            (product) =>
                (product['product_name'] ?? '')
                    .toString()
                    .toLowerCase()
                    .contains(query.toLowerCase()) ||
                (product['brand_name'] ?? '').toString().toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                (product['category_name'] ?? '')
                    .toString()
                    .toLowerCase()
                    .contains(query.toLowerCase()) ||
                (product['description'] ?? '')
                    .toString()
                    .toLowerCase()
                    .contains(query.toLowerCase()) ||
                (product['specification'] ?? '')
                    .toString()
                    .toLowerCase()
                    .contains(query.toLowerCase()) ||
                (product['price'] ?? '').toString().toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                (product['username'] ?? '').toString().toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                (product['business_name'] ?? '')
                    .toString()
                    .toLowerCase()
                    .contains(query.toLowerCase()) ||
                (product['address'] ?? '').toString().toLowerCase().contains(
                  query.toLowerCase(),
                ),
          )
          .toList();
    }
    notifyListeners();
  }

  void clearSearch() {
    searchController.clear();
    _isSearching = false;
    _filteredProducts.clear();
    notifyListeners();
  }

  // ✅ SPEECH TO TEXT FUNCTIONALITY
  void initSpeech() async {
    _speechAvailable = await _speech.initialize();
    print('Speech available: $_speechAvailable');
    print('Speech has permission: ${await _speech.hasPermission}');
    print('Speech is available: ${_speech.isAvailable}');
    notifyListeners();
  }

  Future<void> requestSpeechPermission() async {
    if (!_speechAvailable) {
      _speechAvailable = await _speech.initialize();
      notifyListeners();
    }
  }

  void startListening() async {
    // Try to initialize speech if not available
    if (!_speechAvailable) {
      initSpeech();
      if (!_speechAvailable) {
        print('Speech recognition not available');
        return;
      }
    }

    _isListening = true;
    _lastWords = '';
    notifyListeners();

    try {
      await _speech.listen(
        onResult: (result) {
          _lastWords = result.recognizedWords;
          // Update search field with recognized words in real-time
          searchController.text = _lastWords;
          // Search products with the current recognized text
          searchProducts(_lastWords);

          // If it's a final result, keep the text and stop listening
          if (result.finalResult) {
            _isListening = false;
          }
          notifyListeners();
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: 'en_US',
        onSoundLevelChange: (level) {
          // Optional: Handle sound level changes for visual feedback
        },
      );
    } catch (e) {
      // Handle any errors during speech recognition
      _isListening = false;
      notifyListeners();
      print('Speech recognition error: $e');
    }
  }

  void stopListening() async {
    _isListening = false;
    await _speech.stop();
    notifyListeners();
  }

  void toggleListening() {
    if (_isListening) {
      stopListening();
    } else {
      startListening();
    }
  }

  void cancelListening() async {
    _isListening = false;
    await _speech.cancel();
    notifyListeners();
  }

  // ... ⬇️ existing functions remain unchanged ⬇️

  String _mapTypeCodeToLabel(int code) {
    switch (code) {
      case 1:
        return 'Importer';
      case 2:
        return 'Traders';
      case 3:
        return 'Retailers';
      default:
        return 'Business';
    }
  }

  String get businessTypeName {
    final details = userDetails;
    dynamic value;
    if (details is Map) {
      value = details['business_type'];
    }

    if (value == null) return 'Business';

    if (value is List) {
      final labels = <String>[];
      for (final item in value) {
        if (item is int) {
          labels.add(_mapTypeCodeToLabel(item));
        } else if (item is String) {
          final parsed = int.tryParse(item.trim());
          labels.add(
            parsed != null ? _mapTypeCodeToLabel(parsed) : item.trim(),
          );
        }
      }
      return labels.where((e) => e.isNotEmpty).join(', ').isEmpty
          ? 'Business'
          : labels.join(', ');
    }

    if (value is String && value.contains(',')) {
      final parts = value.split(',');
      final labels = parts
          .map((p) {
            final s = p.trim();
            final parsed = int.tryParse(s);
            return parsed != null ? _mapTypeCodeToLabel(parsed) : s;
          })
          .where((e) => e.isNotEmpty)
          .toList();
      return labels.isEmpty ? 'Business' : labels.join(', ');
    }

    if (value is int) return _mapTypeCodeToLabel(value);
    if (value is String) {
      final parsed = int.tryParse(value.trim());
      if (parsed != null) return _mapTypeCodeToLabel(parsed);
      return value.trim().isEmpty ? 'Business' : value.trim();
    }

    return 'Business';
  }

  void _loadRecentProducts() {
    _recentProducts = [
      {
        'name': 'Dell Inspiron 15',
        'category': 'Laptops',
        'price': '899.99',
        'stock': 5,
      },
      {
        'name': 'iPhone 14 Pro',
        'category': 'Mobile',
        'price': '999.99',
        'stock': 12,
      },
      {
        'name': 'Samsung Monitor 24"',
        'category': 'Monitors',
        'price': '299.99',
        'stock': 8,
      },
    ];
    notifyListeners();
  }

  void _loadUserDetails() async {
    dynamic userData = jsonDecode(await AppLocalStorage.getUserData());
    if (userData['userDataArray'] != null) {
      userDetails = userData['userDataArray'];
    }

    notifyListeners();
  }

  Future<void> fetchHomeData() async {
    _isLoading = true;
    notifyListeners();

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

      // Get subscription details from storage
      String subscriptionDetailsJson =
          await AppLocalStorage.getUserSubscriptionDetails();
      String productLimit = ''; // Default limit

      if (subscriptionDetailsJson.isNotEmpty &&
          subscriptionDetailsJson != 'null') {
        try {
          final Map<String, dynamic> subscriptionDetails = jsonDecode(
            subscriptionDetailsJson,
          );
          print('Subscription details: $subscriptionDetails');

          // Extract product limit from subscription details
          productLimit = subscriptionDetails['search_limit']?.toString() ?? '0';
          print("Product Limit: $productLimit");
        } catch (e) {
          print('Error parsing subscription details: $e');
          productLimit = ''; // Fallback to default
        }
      } else {
        productLimit = '0';
        print("Product Limit: $productLimit");
      }

      final resp = await HomeApi.getHomeData(
        userId: userId,
        productLimit: productLimit,
      );

      _banners = ((resp['banner_arr'] as List?) ?? [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();

      final List<dynamic> arr = (resp['product_arr'] as List?) ?? [];
      _products = arr
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .where((p) => (p['status']?.toString() ?? '0') == '1')
          .toList();

      _notificationCount =
          int.tryParse('${resp['notification_count'] ?? 0}') ?? 0;
    } catch (e) {
      // Keep existing data
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void addProduct(Map<String, dynamic> product) {
    _recentProducts.insert(0, product);
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> refreshData() async {
    setLoading(true);
    await fetchHomeData(); // Refresh actual API data
    _loadRecentProducts(); // Also refresh recent products
    setLoading(false);
  }

  @override
  void dispose() {
    searchController.dispose(); // ✅ Don't forget to clean up
    _speech.cancel(); // Cancel any ongoing speech recognition
    super.dispose();
  }
}
