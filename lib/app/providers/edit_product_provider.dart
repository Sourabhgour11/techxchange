import 'dart:io';

import 'package:TechXChange/app/screens/edit%20product/edit_product_api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../model/category_model.dart';
import '../utilities/app_api_url.dart';
import '../model/app_check_api_status.dart';
import '../screens/add product/app_product_api.dart';
import '../utilities/app_localstorage.dart';
import '../utilities/app_snackbar.dart';

class EditProductProvider extends ChangeNotifier {
  // Form controllers for edit screen
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController brandController = TextEditingController();
  final TextEditingController specificationController = TextEditingController();
  final TextEditingController availableQtyController = TextEditingController();
  final TextEditingController minOrderQtyController = TextEditingController();
  final TextEditingController customCategoryController =
      TextEditingController();
  final TextEditingController customBrandController = TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // State variables
  bool _isLoading = false;
  bool _isPostLoading = false;
  String? _errorMessage;
  String? _successMessage;
  String? _selectedCategory;
  String? _selectedBrand;
  String? _customCategory;
  String? _customBrand;
  final List<File> _productImages = [];

  // Brand and price status for edit
  String? brandId;
  bool showPriceOnDetails = false;

  // Available categories (fetched from API, names only for UI compatibility)
  final List<String> _availableCategories = [];
  bool _isLoadingCategories = false;
  // Map category name -> id (string) to resolve id when user selects by name
  final Map<String, String> _categoryNameToId = {};

  // Available brands
  final List<Brand> _availableBrands = [Brand(id: '0', name: 'Other')];
  bool _isLoadingBrands = false;

  // Field error tracking for individual field validation
  final Map<String, String> _fieldErrors = {};

  // Product ID for editing
  String? _editingProductId;

  // Existing product images (network URLs and their IDs)
  final List<String> _existingImageUrls = [];
  final List<String> _existingImageIds = [];

  // Getters
  bool get isLoading => _isLoading;
  bool get isPostLoading => _isPostLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  String? get selectedCategory => _selectedCategory;
  List<String> get availableCategories => _availableCategories;
  bool get isLoadingCategories => _isLoadingCategories;
  Map<String, String> get categoryNameToId => _categoryNameToId;
  String? get selectedBrand => _selectedBrand;
  List<Brand> get availableBrands => _availableBrands;
  bool get isLoadingBrands => _isLoadingBrands;
  String? get customCategory => _customCategory;
  String? get customBrand => _customBrand;
  List<File> get productImages => _productImages;
  String? get editingProductId => _editingProductId;
  List<String> get existingImageUrls => _existingImageUrls;
  List<String> get existingImageIds => _existingImageIds;

  // For compatibility with edit screen - returns empty list since we're editing single product
  List<dynamic> get products => [];

  // Field error getters
  String? getFieldError(String fieldName) => _fieldErrors[fieldName];
  bool hasFieldError(String fieldName) => _fieldErrors.containsKey(fieldName);

  // Check if "Other" is selected for category
  bool get isOtherCategorySelected => _selectedCategory == 'Others';

  // Check if "Other" is selected for brand
  bool get isOtherBrandSelected => _selectedBrand == 'Other';

  // Set category
  void setCategory(String category) {
    _selectedCategory = category;
    print('selectedCategory: $selectedCategory');
    notifyListeners();
  }

  // Set selected category by name and resolve to ID
  void setSelectedCategory(String categoryName) {
    _selectedCategory = categoryName;
    print('selectedCategory: $selectedCategory');
    notifyListeners();
  }

  // Select single category (replaces previous selection)
  void selectCategory(String category) {
    print('selectCategory: $category');
    _selectedCategory = category;

    // Clear custom category if not "Other"
    if (category != 'Others') {
      _customCategory = null;
    }

    // Fetch brands for this selected category
    _fetchBrandsForCategoryName(category);

    notifyListeners();
  }

  // Load categories from API
  Future<void> loadCategories(BuildContext context) async {
    _isLoadingCategories = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(AppApiUrl.getCategory),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);
        final categoryResponse = CategoryResponse.fromJson(responseData);
        if (categoryResponse.success) {
          _availableCategories.clear();
          _categoryNameToId.clear();
          for (final c in categoryResponse.categories) {
            if (c.categoryName.isNotEmpty) {
              _availableCategories.add(c.categoryName);
              _categoryNameToId[c.categoryName] = c.categoryId.toString();
            }
          }
          // Ensure 'Others' option exists at the end
          if (!_availableCategories.contains('Others')) {
            _availableCategories.add('Others');
          }

          // Resolve the selected category ID to name if we have one
          if (_selectedCategory != null) {
            final categoryName = _categoryNameToId.entries
                .firstWhere(
                  (entry) => entry.value == _selectedCategory,
                  orElse: () => const MapEntry('', ''),
                )
                .key;
            if (categoryName.isNotEmpty) {
              _selectedCategory = categoryName;
            }
          }
        }
      }
    } catch (_) {
      // Silent fail; keep existing categories if any
    } finally {
      _isLoadingCategories = false;
      notifyListeners();
    }
  }

  // Brand selection methods
  void selectBrand(String brandName) {
    print('selectBrand: $brandName');
    final matchedBrand = _availableBrands.firstWhere(
      (b) => b.name.toLowerCase() == brandName.toLowerCase(),
      orElse: () => Brand(id: '0', name: brandName),
    );

    _selectedBrand = matchedBrand.name;
    brandController.text = matchedBrand.name;

    // Clear custom brand if not "Other"
    if (matchedBrand.name != 'Other') {
      _customBrand = null;
    }

    notifyListeners();
  }

  // Load brands for a given category
  Future<void> loadBrandsForCategory({
    required String userId,
    required String categoryId,
  }) async {
    print('loadBrandsForCategory: $userId, $categoryId');
    _isLoadingBrands = true;
    notifyListeners();
    try {
      final result = await AppProductApi.getBrands(
        userId: userId,
        categoryId: categoryId,
      );

      _availableBrands
        ..clear()
        ..addAll(result);

      // Ensure "Other" is included
      if (!_availableBrands.any((b) => b.name == 'Other')) {
        _availableBrands.add(Brand(id: '0', name: 'Other'));
      }
    } catch (_) {
      // leave existing brands
    } finally {
      _isLoadingBrands = false;
      notifyListeners();
    }
  }

  // Resolve category name to id, then call API to fetch brands for current user
  Future<void> _fetchBrandsForCategoryName(String categoryName) async {
    try {
      final String? categoryId = _categoryNameToId[categoryName];
      if (categoryId == null || categoryId.isEmpty) return;

      final dynamic raw = await AppLocalStorage.getUserData();
      if (raw == null) return;
      final dynamic userData = jsonDecode(raw);
      final dynamic userIdDyn = userData['userDataArray']?['user_id'];
      final String userId = userIdDyn?.toString() ?? '';
      if (userId.isEmpty) return;

      await loadBrandsForCategory(userId: userId, categoryId: categoryId);
    } catch (_) {
      // ignore
    }
  }

  // Public method to load brands for a category name
  Future<void> loadBrandsForCategoryName(String categoryName) async {
    await _fetchBrandsForCategoryName(categoryName);
  }

  // Set custom category
  void setCustomCategory(String customCategory) {
    print('setCustomCategory: $customCategory');
    _customCategory = customCategory;
    notifyListeners();
  }

  // Set custom brand
  void setCustomBrand(String customBrand) {
    print('setCustomBrand: $customBrand');
    _customBrand = customBrand;
    brandController.text = customBrand;
    notifyListeners();
  }

  // Set custom category for single product (edit screen)
  void setCustomCategorySingle(String customCategory) {
    print('setCustomCategorySingle: $customCategory');
    _customCategory = customCategory;
    customCategoryController.text = customCategory;
    notifyListeners();
  }

  // Set custom brand for single product (edit screen)
  void setCustomBrandSingle(String customBrand) {
    print('setCustomBrandSingle: $customBrand');
    _customBrand = customBrand;
    customBrandController.text = customBrand;
    notifyListeners();
  }

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set post loading state
  void setPostLoading(bool loading) {
    _isPostLoading = loading;
    notifyListeners();
  }

  // Set error message
  void setError(String? error) {
    _errorMessage = error;
    _successMessage = null;
    notifyListeners();
  }

  // Set success message
  void setSuccess(String? success) {
    _successMessage = success;
    _errorMessage = null;
    notifyListeners();
  }

  // Clear messages
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }

  // Field error management methods
  void setFieldError(String fieldName, String errorMessage) {
    _fieldErrors[fieldName] = errorMessage;
    notifyListeners();
  }

  void clearFieldError(String fieldName) {
    _fieldErrors.remove(fieldName);
    notifyListeners();
  }

  void clearAllFieldErrors() {
    _fieldErrors.clear();
    notifyListeners();
  }

  // Set product ID for editing
  void setEditingProductId(String productId) {
    _editingProductId = productId;
    notifyListeners();
  }

  // Remove existing image URL (local only)
  void removeExistingImageUrl(int index) {
    if (index >= 0 && index < _existingImageUrls.length) {
      _existingImageUrls.removeAt(index);
      if (index < _existingImageIds.length) {
        _existingImageIds.removeAt(index);
      }
      notifyListeners();
    }
  }

  // Delete existing image from server
  Future<bool> deleteExistingImage(
    BuildContext context,
    String productImageId,
  ) async {
    print("Delete Existing Image API Calling........");
    print('deleteExistingImage: $productImageId');

    if (productImageId.isEmpty) {
      print('ERROR: Product Image ID is empty');
      _errorMessage = 'Product Image ID not found';
      _successMessage = null;
      notifyListeners();
      return false;
    }

    _isPostLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      print('Calling EditProductApi.deleteImage with ID: $productImageId');
      final result = await EditProductApi.deleteImage(
        productImageId: productImageId,
      );
      print('Delete Image API result: $result');

      _isPostLoading = false;

      if (result['success'] == true) {
        _successMessage = result['msg'] ?? 'Image deleted successfully';
        _errorMessage = null;
        notifyListeners();

        // Show success snackbar
        if (context.mounted) {
          AppSnackbar.showSuccess(
            context,
            message: result['msg'] ?? 'Image deleted successfully',
          );
        }

        print('Delete image successful');
        return true;
      } else {
        _errorMessage = result['message'] ?? 'Failed to delete image';
        _successMessage = null;
        notifyListeners();

        // Show error snackbar
        if (context.mounted) {
          AppSnackbar.showError(
            context,
            message: result['message'] ?? 'Failed to delete image',
          );
        }

        print('Delete image failed: ${result['message']}');
        return false;
      }
    } catch (e) {
      print('Delete image error: $e');
      _isPostLoading = false;
      _errorMessage = 'An error occurred while deleting the image: $e';
      _successMessage = null;
      notifyListeners();

      // Show error snackbar for exception
      if (context.mounted) {
        AppSnackbar.showError(
          context,
          message: 'An error occurred while deleting the image: $e',
        );
      }

      return false;
    }
  }

  // Image management methods
  void addProductImage(File image) {
    if (_productImages.length < 10) {
      _productImages.add(image);
      notifyListeners();
    }
  }

  void removeImage(int index) {
    if (index >= 0 && index < _productImages.length) {
      _productImages.removeAt(index);
      notifyListeners();
    }
  }

  void removeProductImage(int index) {
    if (index >= 0 && index < _productImages.length) {
      _productImages.removeAt(index);
      notifyListeners();
    }
  }

  void clearAllImages() {
    _productImages.clear();
    notifyListeners();
  }

  bool get canAddMoreImages => _productImages.length < 10;

  // Initialize with existing product data for editing
  void initializeWithProductData(Map<String, dynamic> product) {
    // Clear existing data
    _productImages.clear();
    _existingImageUrls.clear();
    _existingImageIds.clear();

    // Fill in the basic information
    print('Product Data: $product');
    productNameController.text = product['product_name']?.toString() ?? '';
    brandController.text = product['brand_name']?.toString() ?? '';
    descriptionController.text = product['description']?.toString() ?? '';
    priceController.text = product['price']?.toString() ?? '';
    availableQtyController.text = product['available_qty']?.toString() ?? '';
    specificationController.text = product['specification']?.toString() ?? '';
    minOrderQtyController.text = product['min_order_qty']?.toString() ?? '';

    // Set category if available
    if (product['category_name'] != null) {
      _selectedCategory = product['category_name'].toString();
    } else if (product['category_id'] != null) {
      _selectedCategory = product['category_id'].toString();
    }

    // Set brand if available
    if (product['brand_name'] != null) {
      _selectedBrand = product['brand_name'].toString();
    }
    if (product['brand_id'] != null) {
      brandId = product['brand_id'].toString();
    }

    // Initialize custom category and brand controllers if they exist
    if (product['custom_category'] != null) {
      _customCategory = product['custom_category'].toString();
      customCategoryController.text = product['custom_category'].toString();
    }
    if (product['custom_brand'] != null) {
      _customBrand = product['custom_brand'].toString();
      customBrandController.text = product['custom_brand'].toString();
    }

    // Set price display status
    if (product['price_status'] != null) {
      showPriceOnDetails =
          product['price_status'] == 1 || product['price_status'] == '1';
    }

    // Handle images if available
    if (product['images'] != null && product['images'] is List) {
      final images = product['images'] as List;
      print('Processing ${images.length} images from product data');
      for (var image in images) {
        if (image is Map && image['image'] != null) {
          // For existing images, store the network URL and ID
          final String imageUrl = image['image'].toString();
          final String imageId = image['product_image_id']?.toString() ?? '';
          print('Existing image URL: $imageUrl');
          print('Existing image ID: $imageId');

          // Construct the full network URL
          final String fullImageUrl = '${AppApiUrl.imageUrl}$imageUrl';
          print('Full image URL: $fullImageUrl');

          // Add to existing image URLs and IDs lists
          _existingImageUrls.add(fullImageUrl);
          _existingImageIds.add(imageId);
          print('Added existing image URL: $fullImageUrl with ID: $imageId');
          print('Total existing images now: ${_existingImageUrls.length}');
        }
      }
    } else {
      print('No images found in product data or images is not a list');
    }

    notifyListeners();
  }

  // Basic validation for edit form
  bool validateForm() {
    bool isValid = true;

    if (productNameController.text.trim().isEmpty) {
      isValid = false;
    }

    if (descriptionController.text.trim().isEmpty) {
      isValid = false;
    }

    if (priceController.text.trim().isEmpty) {
      isValid = false;
    }

    if (_selectedCategory == null || _selectedCategory!.isEmpty) {
      isValid = false;
    }

    return isValid;
  }

  // Update product method
  Future<bool> updateProduct([BuildContext? context]) async {
    setPostLoading(true);
    clearError();
    clearAllFieldErrors();

    try {
      // Get user data
      final String raw = await AppLocalStorage.getUserData();
      String approveStatus = '0';
      String userId = '';
      if (raw.isNotEmpty) {
        final dynamic userData = jsonDecode(raw);
        approveStatus =
            userData['userDataArray']?['product_approve_status']?.toString() ??
            '0';
        userId = userData['userDataArray']?['user_id']?.toString() ?? '';
      }

      // Resolve category_id
      String resolvedCategoryId = '0';
      final String selectedCat = selectedCategory ?? '';
      if (selectedCat == 'Others') {
        print('Other Category Resolved for edit: $selectedCat');
        // Create category first
        final String name = customCategoryController.text.trim();
        if (name.isNotEmpty) {
          try {
            resolvedCategoryId = await AppProductApi.addCategoryReturnId(name);
            print('Other Category Resolved for edit: $resolvedCategoryId');
            if (resolvedCategoryId.toString().isEmpty) {
              setError('Failed to create category. Please try again.');
              setPostLoading(false);
              return false;
            }
          } catch (e) {
            setError('Failed to create category. $e');
            setPostLoading(false);
            return false;
          }
        }
      } else {
        final String? mapped = _categoryNameToId[selectedCat];
        print('Category Resolved for edit: $mapped');
        resolvedCategoryId = mapped ?? '0';
      }

      // Resolve brand_id (optional). If "Other" and custom provided, create it
      int resolvedBrandId = 0;
      final String brandText = brandController.text.trim();
      final bool otherSelected =
          brandText.toLowerCase() == 'other' || isOtherBrandSelected;
      final bool hasCustomBrand = customBrandController.text.trim().isNotEmpty;

      if (!otherSelected && !hasCustomBrand) {
        // If a brand was selected from the dropdown, we should already have its id
        if ((brandId ?? '').isNotEmpty) {
          resolvedBrandId = int.tryParse(brandId!) ?? 0;
          print(
            'Brand id from selection for edit: $brandId -> $resolvedBrandId',
          );
        } else if (brandText.isNotEmpty) {
          // Backward compatibility: try to parse text as id
          resolvedBrandId = int.tryParse(brandText) ?? 0;
          print('Brand parsed id (fallback) for edit: $resolvedBrandId');
          // If still zero, try to map from available brands by name
          if (resolvedBrandId == 0) {
            try {
              final Brand matchedByName = _availableBrands.firstWhere(
                (b) => b.name.trim().toLowerCase() == brandText.toLowerCase(),
                orElse: () => Brand(id: '0', name: 'Other'),
              );
              final int byNameId = int.tryParse(matchedByName.id) ?? 0;
              if (byNameId > 0) {
                resolvedBrandId = byNameId;
                brandId = matchedByName.id;
                print('Brand id resolved by name for edit: $resolvedBrandId');
              }
            } catch (_) {}
          }
        }
      } else {
        final String custom = customBrandController.text.trim();
        if (custom.isNotEmpty && resolvedCategoryId != '0') {
          try {
            final String id = await AppProductApi.addBrandReturnId(
              categoryId: resolvedCategoryId,
              brandName: custom,
            );
            resolvedBrandId = int.tryParse(id) ?? 0;
            print(
              'Other Brand Resolved (created) for edit id: $resolvedBrandId',
            );

            // Fallback: if API didn't return id, fetch brand list and match by name
            if (resolvedBrandId == 0) {
              int attempts = 0;
              while (attempts < 3 && resolvedBrandId == 0) {
                final List<Brand> brands = await AppProductApi.getBrands(
                  userId: userId,
                  categoryId: resolvedCategoryId,
                );
                final Brand matched = brands.firstWhere(
                  (b) => b.name.trim().toLowerCase() == custom.toLowerCase(),
                  orElse: () => Brand(id: '0', name: 'Other'),
                );
                final int fallbackId = int.tryParse(matched.id) ?? 0;
                if (fallbackId > 0) {
                  resolvedBrandId = fallbackId;
                  brandId = matched.id;
                  brandController.text = matched.name;
                  print(
                    'Other Brand Fallback matched for edit id: $resolvedBrandId',
                  );
                  break;
                }
                attempts++;
                if (attempts < 3) {
                  await Future.delayed(const Duration(milliseconds: 400));
                }
              }
            }
          } catch (e) {
            setError('Failed to create brand. $e');
            setPostLoading(false);
            return false;
          }
        }
      }

      // Build product payload using main controllers
      final Map<String, dynamic> productPayload = {
        'product_name': productNameController.text.trim(),
        'category_id': int.tryParse(resolvedCategoryId) ?? 0,
        'specification': specificationController.text.trim(),
        'product_description': descriptionController.text.trim(),
        'price': int.tryParse(priceController.text.trim()) ?? 0,
        'quantity': int.tryParse(minOrderQtyController.text.trim()) ?? 0,
        'avg_quantity': int.tryParse(availableQtyController.text.trim()) ?? 0,
        'user_id': int.tryParse(userId) ?? 0,
        'brand_id': resolvedBrandId,
        'price_status': showPriceOnDetails ? 1 : 0,
      };

      // Add product ID if available (for edit)
      if (_editingProductId != null && _editingProductId!.isNotEmpty) {
        productPayload['product_id'] = _editingProductId;
        productPayload['id'] = _editingProductId; // Try both field names
      }

      print('Edit Product Details :- $productPayload');

      // Collect image file paths
      final Map<int, List<String>> imagesMap = {};
      imagesMap[0] = productImages.map((f) => f.path).toList();

      // Call edit product API
      print('Edit Product Api Calling..............');
      print('Edit Product Payload: $productPayload');
      final response = await EditProductApi.editProduct(
        product: productPayload,
        imageFilePathsByProduct: imagesMap,
        approveStatus: approveStatus,
      );

      if (!response['success']) {
        // Show the actual API error message
        if (context != null && context.mounted) {
          AppSnackbar.showSafe(
            context,
            message: response['message'],
            type: SnackBarType.error,
          );
        } else {
          setError(response['message']);
        }
        setPostLoading(false);
        return false;
      }

      // Show success message
      if (context != null && context.mounted) {
        AppSnackbar.showSafe(
          context,
          message: 'Product updated successfully!',
          type: SnackBarType.success,
        );
      } else {
        setSuccess('Product updated successfully!');
      }
      setPostLoading(false);
      return true;
    } catch (e) {
      if (context != null && context.mounted) {
        AppSnackbar.showSafe(
          context,
          message: 'Failed to update product: ${e.toString()}',
          type: SnackBarType.error,
        );
      } else {
        setError('Failed to update product: ${e.toString()}');
      }
      setPostLoading(false);
      return false;
    }
  }

  // Clear form
  void clearForm() {
    productNameController.clear();
    descriptionController.clear();
    priceController.clear();
    brandController.clear();
    specificationController.clear();
    availableQtyController.clear();
    minOrderQtyController.clear();
    customCategoryController.clear();
    customBrandController.clear();
    _selectedCategory = null;
    _selectedBrand = null;
    _customCategory = null;
    _customBrand = null;
    _productImages.clear();
    _existingImageUrls.clear();
    _existingImageIds.clear();
    _errorMessage = null;
    _successMessage = null;
    _editingProductId = null;
    brandId = null;
    showPriceOnDetails = false;
    clearAllFieldErrors();
    notifyListeners();
  }

  // Method to set show price on details
  void setShowPriceOnDetails(bool value) {
    showPriceOnDetails = value;
    notifyListeners();
  }

  // Method to delete product
  Future<bool> deleteProduct(BuildContext context, String id) async {
    print("Delete Product Api Calling........");
    print('deleteProduct: $id');
    print('_editingProductId: $_editingProductId');

    if (id.isEmpty) {
      print('ERROR: Product ID is empty');
      _errorMessage = 'Product ID not found';
      _successMessage = null;
      notifyListeners();
      return false;
    }

    _isPostLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      print('Calling EditProductApi.deleteProduct with ID: $id');
      final result = await EditProductApi.deleteProduct(productId: id);
      print('Delete API result: $result');

      _isPostLoading = false;

      if (result['success'] == true) {
        _successMessage = result['msg'] ?? 'Product deleted successfully';
        _errorMessage = null;
        notifyListeners();

        // Show success snackbar
        if (context.mounted) {
          AppSnackbar.showSuccess(
            context,
            message: result['msg'] ?? 'Product deleted successfully',
          );
        }

        print('Delete successful');
        return true;
      } else {
        _errorMessage = result['message'] ?? 'Failed to delete product';
        _successMessage = null;
        notifyListeners();

        // Show error snackbar
        if (context.mounted) {
          AppSnackbar.showError(
            context,
            message: result['message'] ?? 'Failed to delete product',
          );
        }

        print('Delete failed: ${result['message']}');
        return false;
      }
    } catch (e) {
      print('Delete error: $e');
      _isPostLoading = false;
      _errorMessage = 'An error occurred while deleting the product: $e';
      _successMessage = null;
      notifyListeners();

      // Show error snackbar for exception
      if (context.mounted) {
        AppSnackbar.showError(
          context,
          message: 'An error occurred while deleting the product: $e',
        );
      }

      return false;
    }
  }

  @override
  void dispose() {
    productNameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    brandController.dispose();
    specificationController.dispose();
    availableQtyController.dispose();
    minOrderQtyController.dispose();
    customCategoryController.dispose();
    customBrandController.dispose();
    super.dispose();
  }
}
