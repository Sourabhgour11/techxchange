import 'package:TechXChange/app/utilities/app_api_url.dart';
import 'package:TechXChange/app/utilities/app_localstorage.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductDetailsProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isFavorite = false;
  bool _isLoadingOwnerDetails = false; // Add this
  int _quantity = 1;
  String _selectedSize = '';
  String _selectedColor = '';

  // Product details
  Map<String, dynamic>? _productDetails;
  List<dynamic> _productImages = [];

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoadingOwnerDetails => _isLoadingOwnerDetails;
  bool get isFavorite => _isFavorite;
  int get quantity => _quantity;
  String get selectedSize => _selectedSize;
  String get selectedColor => _selectedColor;
  Map<String, dynamic>? get productDetails => _productDetails;
  List<dynamic> get productImages => _productImages;

  // Methods
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void toggleFavorite() {
    _isFavorite = !_isFavorite;
    notifyListeners();
  }

  void incrementQuantity() {
    _quantity++;
    notifyListeners();
  }

  void decrementQuantity() {
    if (_quantity > 1) {
      _quantity--;
      notifyListeners();
    }
  }

  void setLoadingOwnerDetails(bool loading) {
    _isLoadingOwnerDetails = loading;
    notifyListeners();
  }

  void setSelectedSize(String size) {
    _selectedSize = size;
    notifyListeners();
  }

  void setSelectedColor(String color) {
    _selectedColor = color;
    notifyListeners();
  }

  Future<void> fetchProductDetails({
    required int userId,
    required int productId,
  }) async {
    print("AddProduct Api Calling.... UserID$userId ProductId$productId");
    setLoading(true);

    try {
      final String token = await AppLocalStorage.getUserToken();
      final response = await http.get(
        Uri.parse(
          '${AppApiUrl.getproductDetails}?user_id=$userId&product_id=$productId',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      print("Response Code ${response.statusCode}");
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        print("Data $data");
        if (data['success'] == true) {
          _productDetails = data['product_detail'];
          _productImages = _productDetails?['images'] ?? [];
          print("Product Details :- $_productDetails");
          print("Products Images : $_productImages");
          // Update favorite status based on API response
          _isFavorite = (_productDetails?['like_status'] == 1);
          viewProductApi(productId.toString(), userId.toString());
          notifyListeners();
        } else {
          throw Exception(
            data['msg']?.join(', ') ?? 'Failed to fetch product details',
          );
        }
      } else {
        throw Exception(
          'Failed to load product details: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Error fetching product details: $e');
      rethrow;
    } finally {
      setLoading(false);
    }
  }

  Future<void> viewProductApi(String productId, String userId) async {
    final String apiUrl =
        AppApiUrl.viewProduct; // replace with your actual API URL

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'product_id': productId, 'user_id': userId}),
      );
      print("View Product Api Response : ${response.statusCode}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Handle the response data if needed
        print('Product viewed successfully: $data');
      } else {
        // Handle non-200 responses
        print('Failed to view product. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      // Handle exceptions like network errors
      print('An error occurred: $e');
    }
  }

  Future<void> viewUserDetails(String otherUserId, String ourUserId) async {
    // Only proceed if not already loading
    if (_isLoadingOwnerDetails) return;

    setLoadingOwnerDetails(true);

    final String apiUrl = AppApiUrl.viewUser;
    print("ViewUserDetails API Calling......");

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'other_user_id': otherUserId, 'user_id': ourUserId}),
      );

      print("View User Details Api Response : ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('User details fetched successfully: $data');
        // Store the user details if needed
        // _ownerDetails = data; // You might want to add this
      } else {
        print(
          'Failed to fetch user details. Status code: ${response.statusCode}',
        );
        print('Response body: ${response.body}');
        throw Exception('Failed to load user details');
      }
    } catch (e) {
      print('An error occurred while fetching user details: $e');
      rethrow; // Re-throw to handle in the UI
    } finally {
      setLoadingOwnerDetails(false);
    }
  }

  Future<void> likeUnlikeApi(String productId, String userId) async {
    final String apiUrl = AppApiUrl.likeUnlike;
    final String token = await AppLocalStorage.getUserToken();
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'product_id': productId, 'user_id': userId}),
      );

      print("Like/Unlike API Response : ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Update the local like status based on API response
        if (data['success'] == true) {
          // You might want to update the like status based on the API response
          // For example, if the API returns the new like status:
          if (data.containsKey('like_status')) {
            // Update the product details if they exist
            if (_productDetails != null) {
              _productDetails!['like_status'] = data['like_status'];
            }
            notifyListeners();
          }
        }

        print('Like/Unlike action successful: $data');
      } else {
        print(
          'Failed to like/unlike product. Status code: ${response.statusCode}',
        );
        print('Response body: ${response.body}');
        throw Exception('Failed to update like status');
      }
    } catch (e) {
      print('An error occurred in like/unlike API: $e');
      rethrow;
    }
  }

  Future<void> buyNow() async {
    setLoading(true);

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // Handle buy now logic here
      print(
        'Buy now: Quantity: $_quantity, Size: $_selectedSize, Color: $_selectedColor',
      );
    } catch (e) {
      print('Error processing purchase: $e');
    } finally {
      setLoading(false);
    }
  }

  // Helper methods to access product details easily
  String get productName => _productDetails?['product_name'] ?? '';
  String get productDescription => _productDetails?['description'] ?? '';
  String get minOrderQty => _productDetails?['quantity'].toString() ?? '';
  String get availableQty =>
      _productDetails?['available_quantity'].toString() ?? '';
  double get productPrice => (_productDetails?['price'] ?? 0).toDouble();
  String get sellerName => _productDetails?['username'] ?? '';
  String get sellerContact => _productDetails?['mobile'] ?? '';
  String get sellerEmail => _productDetails?['email'] ?? '';
  String get sellerAddress => _productDetails?['address'] ?? '';
  String get specifications => _productDetails?['specification'] ?? '';
  String get brandName => _productDetails?['brand_name'] ?? '';
  String get categoryName => _productDetails?['category_name'] ?? '';
  get productId => _productDetails?['product_id'] ?? "0";
  int get likeStatus => _productDetails?['like_status'] ?? 0;
}
