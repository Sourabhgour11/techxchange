import 'dart:convert';
import 'package:TechXChange/app/utilities/app_Images.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../model/app_check_api_status.dart';
import '../utilities/app_api_url.dart';
import '../utilities/app_localstorage.dart';

class SubCategoryProvider extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();

  List<Map<String, dynamic>> _filteredProducts = [];
  List<Map<String, dynamic>> _allProducts = [];
  String _selectedCategory = '';
  String _selectedCategoryId = '';
  String _sortBy = 'name';
  bool _isLoading = false;
  String _errorMessage = '';

  // Speech to Text
  late stt.SpeechToText _speech;
  bool _isListening = false;
  bool _speechAvailable = false;
  String _lastWords = '';

  // Getters
  List<Map<String, dynamic>> get filteredProducts => _filteredProducts;
  List<Map<String, dynamic>> get allProducts => _allProducts;
  String get selectedCategory => _selectedCategory;
  String get sortBy => _sortBy;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // Speech getters
  bool get isListening => _isListening;
  bool get speechAvailable => _speechAvailable;
  String get lastWords => _lastWords;

  SubCategoryProvider() {
    _speech = stt.SpeechToText();
    initSpeech();
  }

  // Initialize with category
  void initializeWithCategory(String categoryName, String categoryId) {
    _selectedCategory = categoryName;
    _selectedCategoryId = categoryId;
    _loadProductsFromApi(categoryId);
  }

  // Load products from API
  Future<void> _loadProductsFromApi(String categoryId) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      print("Product by Category Api Calling .....");
      final String token = await AppLocalStorage.getUserToken();
      final String raw = await AppLocalStorage.getUserData();
      final dynamic userData = raw.isNotEmpty ? jsonDecode(raw) : {};
      final String userId =
          userData['userDataArray']?['user_id']?.toString() ?? '';
      if (userId.isEmpty) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      String subscriptionDetailsJson =
          await AppLocalStorage.getUserSubscriptionDetails();
      String productLimit = '0'; // Default limit

      if (subscriptionDetailsJson.isNotEmpty &&
          subscriptionDetailsJson != 'null') {
        try {
          final Map<String, dynamic> subscriptionDetails = jsonDecode(
            subscriptionDetailsJson,
          );
          print('Subscription details: $subscriptionDetails');
          productLimit = subscriptionDetails['search_limit']?.toString() ?? '0';
          print("Product Limit: $productLimit");
        } catch (e) {
          print('Error parsing subscription details: $e');
          productLimit = '0'; // Fallback to default
        }
      } else {
        productLimit = '0';
        print("Product Limit: $productLimit");
      }

      print(userId);
      Uri url = Uri.parse(
        "${AppApiUrl.getProductCategoryWise}?user_id=$userId&category_id=$categoryId&product_limit=$productLimit",
      );
      print("Url :- $url");
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      print("Url : $url");

      print('Category API status: ${response.statusCode}');
      print('Category API body: ${response.body}');

      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);
        if (responseData['product_arr'] != 'NA' &&
            responseData['product_arr'] != null) {
          final List<dynamic> products = responseData['product_arr'] ?? [];
          print("Products $products");

          // Convert API response to your product format
          _allProducts = _convertApiResponseToProducts(products);
          _filteredProducts = List.from(_allProducts);
          _sortProducts();

          print("Loaded ${_allProducts.length} products from API");
        } else {}
      } else {
        _errorMessage = 'Failed to load products. Please try again.';
        // Fallback to mock data if API fails
        _loadMockProductsAsFallback();
      }
    } catch (e) {
      _errorMessage = 'Network error: $e';
      print("Exception occurred: $e");
      // Fallback to mock data on error
      _loadMockProductsAsFallback();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Convert API response to your product format
  List<Map<String, dynamic>> _convertApiResponseToProducts(
    List<dynamic> apiProducts,
  ) {
    return apiProducts.map<Map<String, dynamic>>((product) {
      // Handle images - extract image paths from the images array
      List<String> imageUrls = [];
      if (product['images'] != null && product['images'] is List) {
        imageUrls = (product['images'] as List)
            .where((image) => image['image'] != null)
            .map<String>((image) => image['image'].toString())
            .toList();
      }

      // Use the first image as the main image, or placeholder if no images
      String mainImage = imageUrls.isNotEmpty
          ? imageUrls.first
          : AppImages.categoryPlaceholder;

      return {
        'id': product['product_id']?.toString() ?? '',
        'name': product['product_name'] ?? 'NA',
        'price': double.tryParse(product['price']?.toString() ?? '0') ?? 0.0,
        'rating':
            double.tryParse(product['rating']?.toString() ?? '4.0') ?? 4.0,
        'image': mainImage, // Single image for main display
        'images': imageUrls, // All images for detail view
        'description': product['description'] ?? 'NA',
        'category': product['category_name'] ?? _selectedCategory,
        'brand': product['brand_name'] ?? 'NA',
        'specification': product['specification'] ?? 'NA',
        'condition': product['condition'] ?? 'NA',
        'location': product['location'] ?? 'NA',
        'owner': product['username'] ?? 'NA',
        'ownerEmail': product['owner_email'] ?? 'NA',
        'ownerPhone': product['mobile'] ?? ' NA',
        'business_name': product['business_name'] ?? 'NA',
        'likeStatus': product['like_status'] ?? '0',
        'priceStatus': product['price_status'] ?? '0',
      };
    }).toList();
  }

  // Fallback to mock data if API fails
  void _loadMockProductsAsFallback() {
    _allProducts = _getMockProductsForCategory(_selectedCategory);
    _filteredProducts = List.from(_allProducts);
    _sortProducts();
  }

  // Your existing mock data method (keep this as fallback)
  List<Map<String, dynamic>> _getMockProductsForCategory(String category) {
    // Your existing mock data implementation...
    switch (category.toLowerCase()) {
      case 'laptops':
        return [
          // Your existing laptop data...
        ];
      // ... other cases
      default:
        return [
          {
            'id': '30',
            'name': 'Sample Product',
            'price': 299.99,
            'rating': 4.0,
            'image': 'lib/assets/images/placeholder.jpg',
            'images': [
              'lib/assets/images/placeholder.jpg',
            ], // Add images array for consistency
            'description': 'Sample product description',
            'category': category,
            'brand': 'Generic',
            'condition': 'New',
            'location': 'Unknown',
            'owner': 'Unknown',
            'ownerEmail': 'unknown@example.com',
            'ownerPhone': '+1 (555) 000-0000',
          },
        ];
    }
  }

  // Your existing methods (search, sort, etc.)
  void searchProducts(String query) {
    if (query.isEmpty) {
      _filteredProducts = List.from(_allProducts);
    } else {
      print("Products 187: $_allProducts");
      _filteredProducts = _allProducts
          .where(
            (product) =>
                product['name'].toLowerCase().contains(query.toLowerCase()) ||
                product['brand'].toLowerCase().contains(query.toLowerCase()) ||
                product['owner'].toLowerCase().contains(query.toLowerCase()) ||
                product['description'].toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                product['specification'].toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                product['category'].toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                (product['business_name'] ?? '')
                    .toString()
                    .toLowerCase()
                    .contains(query.toLowerCase()),
          )
          .toList();
    }
    _sortProducts();
    notifyListeners();
  }

  void sortProducts(String sortType) {
    _sortBy = sortType;
    _sortProducts();
    notifyListeners();
  }

  void _sortProducts() {
    switch (_sortBy) {
      case 'name':
        _filteredProducts.sort((a, b) => a['name'].compareTo(b['name']));
        break;
      case 'price':
        _filteredProducts.sort(
          (a, b) => (a['price'] as double).compareTo(b['price'] as double),
        );
        break;
      case 'category_name':
        _filteredProducts.sort(
          (a, b) => a['category_name'].compareTo(b['category_name']),
        );
        break;
      case 'brand_name':
        _filteredProducts.sort(
          (a, b) => a['brand_name'].compareTo(b['brand_name']),
        );
        break;
      case 'rating':
        _filteredProducts.sort(
          (a, b) => (b['rating'] as double).compareTo(a['rating'] as double),
        );
        break;
    }
  }

  void clearSearch() {
    searchController.clear();
    _filteredProducts = List.from(_allProducts);
    _sortProducts();
    notifyListeners();
  }

  // ✅ SPEECH TO TEXT FUNCTIONALITY
  void initSpeech() async {
    _speechAvailable = await _speech.initialize();
    print('SubCategoryProvider - Speech available: $_speechAvailable');
    print(
      'SubCategoryProvider - Speech has permission: ${await _speech.hasPermission}',
    );
    print('SubCategoryProvider - Speech is available: ${_speech.isAvailable}');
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
        print('SubCategoryProvider - Speech recognition not available');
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
      print('SubCategoryProvider - Speech recognition error: $e');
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

  void refreshProducts() {
    if (_selectedCategoryId.isNotEmpty) {
      _loadProductsFromApi(_selectedCategoryId);
    }
  }

  Future<void> refreshData() async {
    if (_selectedCategoryId.isNotEmpty) {
      await _loadProductsFromApi(_selectedCategoryId);
    }
  }

  // Helper method to get all images for a specific product
  List<String> getProductImages(String productId) {
    final product = _allProducts.firstWhere(
      (p) => p['id'] == productId,
      orElse: () => {'images': []},
    );
    return List<String>.from(product['images'] ?? []);
  }

  @override
  void dispose() {
    searchController.dispose();
    _speech.cancel(); // Cancel any ongoing speech recognition
    super.dispose();
  }
}
