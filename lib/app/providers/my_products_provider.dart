import 'package:TechXChange/app/providers/edit_product_provider.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../utilities/app_api_url.dart';
import '../utilities/app_localstorage.dart';
import '../utilities/app_colors.dart';

class MyProductsProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _myProducts = [];
  List<Map<String, dynamic>> _filteredProducts = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _sortBy = 'date';
  String _sortOrder = 'desc';
  String _statusFilter = 'all';

  // Speech to Text
  late stt.SpeechToText _speech;
  bool _isListening = false;
  bool _speechAvailable = false;
  String _lastWords = '';

  // Getters
  List<Map<String, dynamic>> get myProducts => _myProducts;
  List<Map<String, dynamic>> get filteredProducts => _filteredProducts;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;
  String get sortOrder => _sortOrder;
  String get statusFilter => _statusFilter;

  // Speech getters
  bool get isListening => _isListening;
  bool get speechAvailable => _speechAvailable;
  String get lastWords => _lastWords;

  // Statistics
  int get totalProducts => _myProducts.length;
  int get publishedProducts =>
      _myProducts.where((p) => p['status'] == 'published').length;
  int get pendingProducts =>
      _myProducts.where((p) => p['status'] == 'pending').length;
  int get rejectedProducts =>
      _myProducts.where((p) => p['status'] == 'rejected').length;

  MyProductsProvider() {
    _speech = stt.SpeechToText();
    fetchMyProducts();
    initSpeech();
  }

  // Fetch my products from API and parse product_arr
  Future<void> fetchMyProducts() async {
    setLoading(true);
    try {
      final String raw = await AppLocalStorage.getUserData();
      final token = await AppLocalStorage.getUserToken();
      print("Token : $token");
      final dynamic userData = raw.isNotEmpty ? jsonDecode(raw) : {};
      final String userId =
          userData['userDataArray']?['user_id']?.toString() ?? '';
      if (userId.isEmpty) {
        _myProducts = [];
        _filteredProducts = [];
        setLoading(false);
        return;
      }

      final uri = Uri.parse('${AppApiUrl.getMyProduct}?user_id=$userId');
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      print("My Product Api Calling.........");
      print("Status Code : ${response.statusCode}");
      if (response.statusCode < 200 || response.statusCode >= 300) {
        _myProducts = [];
        _filteredProducts = [];
        setLoading(false);
        return;
      }

      final Map<String, dynamic> body = jsonDecode(response.body);
      print("Success : $body");
      if (body['success'] == true) {
        final List<dynamic> arr = (body['product_arr'] as List?) ?? [];
        print("Bode : $body");
        _myProducts = arr
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .map(
              (p) => {
                'id': p['product_id']?.toString() ?? '',
                'name': p['product_name']?.toString() ?? '',
                'brand': p['brand_name']?.toString() ?? '',
                'category': p['category_name']?.toString() ?? '',
                'price': p['price']?.toString() ?? '0',
                'image':
                    (p['images'] is List && (p['images'] as List).isNotEmpty)
                    ? '${p['images'][0]['image']}'
                    : '',
                'description': p['description']?.toString() ?? '',
                'status': (p['status']?.toString() ?? '0') == '1'
                    ? 'published'
                    : ((p['status']?.toString() ?? '0') == '0'
                          ? 'pending'
                          : 'rejected'),
                'stock':
                    int.tryParse(p['available_qty']?.toString() ?? '0') ?? 0,
                'views': 0,
                'likes': 0,
                'dateAdded': p['createtime']?.toString() ?? '',
                'isInStock':
                    (int.tryParse(p['available_qty']?.toString() ?? '0') ?? 0) >
                    0,
                'raw': p,
              },
            )
            .toList();
      } else {}

      _applyFilters();
      notifyListeners();
    } catch (_) {
      _myProducts = [];
      _filteredProducts = [];
    } finally {
      setLoading(false);
    }
  }

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Search products
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  // Sort products
  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    _applyFilters();
    notifyListeners();
  }

  // Set sort order
  void setSortOrder(String order) {
    _sortOrder = order;
    _applyFilters();
    notifyListeners();
  }

  // Filter by status
  void setStatusFilter(String status) {
    _statusFilter = status;
    _applyFilters();
    notifyListeners();
  }

  // Apply filters and sorting
  void _applyFilters() {
    _filteredProducts = List.from(_myProducts);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      _filteredProducts = _filteredProducts.where((product) {
        return product['name'].toString().toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            product['brand'].toString().toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            product['category'].toString().toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            product['description'].toString().toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            product['price'].contains(_searchQuery.toLowerCase()) ||
            (product['business_name'] ?? '').toString().toLowerCase().contains(
              _searchQuery.toLowerCase(),
            );
      }).toList();
    }

    // Apply status filter
    if (_statusFilter != 'all') {
      _filteredProducts = _filteredProducts.where((product) {
        return product['status'] == _statusFilter;
      }).toList();
    }

    // Apply sorting
    _filteredProducts.sort((a, b) {
      int comparison = 0;

      switch (_sortBy) {
        case 'name':
          comparison = a['name'].toString().compareTo(b['name'].toString());
          break;
        case 'brand':
          comparison = a['brand'].toString().compareTo(b['brand'].toString());
          break;
        case 'price':
          comparison = double.parse(
            a['price'].toString(),
          ).compareTo(double.parse(b['price'].toString()));
          break;
        case 'date':
          comparison = a['dateAdded'].compareTo(b['dateAdded']);
          break;
        case 'views':
          comparison = (a['views'] as int).compareTo(b['views'] as int);
          break;
        case 'likes':
          comparison = (a['likes'] as int).compareTo(b['likes'] as int);
          break;
        default:
          comparison = a['dateAdded'].compareTo(b['dateAdded']);
      }

      return _sortOrder == 'desc' ? -comparison : comparison;
    });
  }

  // Add new product
  void addProduct(Map<String, dynamic> product) {
    final newProduct = {
      ...product,
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'status': 'pending',
      'brand': 'Unknown',
      'views': 0,
      'likes': 0,
      'dateAdded': DateTime.now(),
      'isInStock': true,
    };
    _myProducts.insert(0, newProduct);
    _applyFilters();
    notifyListeners();
  }

  // Update product
  void updateProduct(String id, Map<String, dynamic> updatedProduct) {
    final index = _myProducts.indexWhere((product) => product['id'] == id);
    if (index != -1) {
      _myProducts[index] = {..._myProducts[index], ...updatedProduct};
      _applyFilters();
      notifyListeners();
    }
  }

  // Delete product
  Future<void> deleteProduct(BuildContext context, String id) async {
    print("Delete Product ID 248 : $id");
    final success = await EditProductProvider().deleteProduct(context, id);
    if (success) {
      // Refresh data from API instead of just removing from local list
      await refreshData();

      // Show success message safely
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Product deleted successfully'),
            backgroundColor: AppColors.greenColor,
          ),
        );
      }
    } else {
      // Show error message safely
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete product'),
            backgroundColor: AppColors.errorColor,
          ),
        );
      }
    }
  }

  // Toggle product status
  void toggleProductStatus(String id) {
    final index = _myProducts.indexWhere((product) => product['id'] == id);
    if (index != -1) {
      final currentStatus = _myProducts[index]['status'];
      String newStatus;

      switch (currentStatus) {
        case 'pending':
          newStatus = 'published';
          break;
        case 'published':
          newStatus = 'pending';
          break;
        default:
          newStatus = 'pending';
      }

      _myProducts[index]['status'] = newStatus;
      _applyFilters();
      notifyListeners();
    }
  }

  // Toggle stock status
  void toggleStockStatus(String id) {
    final index = _myProducts.indexWhere((product) => product['id'] == id);
    if (index != -1) {
      _myProducts[index]['isInStock'] = !_myProducts[index]['isInStock'];
      _applyFilters();
      notifyListeners();
    }
  }

  // Refresh data
  Future<void> refreshData() async {
    print('MyProductsProvider: refreshData called');
    await fetchMyProducts();
    print('MyProductsProvider: refreshData completed');
  }

  // Clear filters
  void clearFilters() {
    _searchQuery = '';
    _sortBy = 'date';
    _sortOrder = 'desc';
    _statusFilter = 'all';
    _applyFilters();
    notifyListeners();
  }

  // ✅ SPEECH TO TEXT FUNCTIONALITY
  void initSpeech() async {
    _speechAvailable = await _speech.initialize();
    print('MyProductsProvider - Speech available: $_speechAvailable');
    print(
      'MyProductsProvider - Speech has permission: ${await _speech.hasPermission}',
    );
    print('MyProductsProvider - Speech is available: ${_speech.isAvailable}');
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
        print('MyProductsProvider - Speech recognition not available');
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
          // Update search query with recognized words in real-time
          _searchQuery = _lastWords;
          // Apply filters with the current recognized text
          _applyFilters();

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
      print('MyProductsProvider - Speech recognition error: $e');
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

  @override
  void dispose() {
    _speech.cancel(); // Cancel any ongoing speech recognition
    super.dispose();
  }
}
