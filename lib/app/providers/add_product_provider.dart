import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../model/category_model.dart';
import '../utilities/app_api_url.dart';
import '../model/app_check_api_status.dart';
import '../screens/add product/app_product_api.dart';
import '../utilities/app_localstorage.dart';
import '../utilities/draft_storage.dart';

// One product entry for tabular input
class ProductEntry {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController brandController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController minOrderQtyController = TextEditingController();
  final TextEditingController availableQtyController = TextEditingController();
  final TextEditingController specController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final List<File> images = [];

  // Speech to Text for this product entry
  late stt.SpeechToText _speech;
  bool _isListening = false;
  bool _speechAvailable = false;
  String _lastWords = '';
  String _currentField = ''; // Track which field is being spoken to

  // Individual category for each product
  String? selectedCategory;
  String? customCategory;
  String? customBrand;
  String? brandId;
  bool showPriceOnDetails = false; // Default to hiding price on details

  // Validation states for visual feedback
  bool isCategoryValid = true;
  bool isNameValid = true;
  bool isSpecValid = true;
  bool isDescriptionValid = true;
  bool isPriceValid = true;
  bool isQuantityValid = true;
  bool isMinOrderValid = true;
  bool isImageValid = true;

  // Speech getters
  bool get isListening => _isListening;
  bool get speechAvailable => _speechAvailable;
  String get lastWords => _lastWords;
  String get currentField => _currentField;

  ProductEntry() {
    _speech = stt.SpeechToText();
    // Initialize speech asynchronously
    initSpeech();
  }

  // ✅ SPEECH TO TEXT FUNCTIONALITY
  Future<void> initSpeech() async {
    _speechAvailable = await _speech.initialize();
    print('ProductEntry - Speech available: $_speechAvailable');
    print(
      'ProductEntry - Speech has permission: ${await _speech.hasPermission}',
    );
    print('ProductEntry - Speech is available: ${_speech.isAvailable}');
  }

  void startListening(String fieldName) async {
    print('ProductEntry - startListening called for field: $fieldName');
    print('ProductEntry - Speech available: $_speechAvailable');

    // Try to initialize speech if not available
    if (!_speechAvailable) {
      print('ProductEntry - Speech not available, initializing...');
      await initSpeech();
      if (!_speechAvailable) {
        print(
          'ProductEntry - Speech recognition not available after initialization',
        );
        return;
      }
    }

    print('ProductEntry - Starting speech recognition for field: $fieldName');
    _isListening = true;
    _lastWords = '';
    _currentField = fieldName;

    try {
      await _speech.listen(
        onResult: (result) {
          print('ProductEntry - Speech result: ${result.recognizedWords}');
          print('ProductEntry - Final result: ${result.finalResult}');
          _lastWords = result.recognizedWords;

          // Update the appropriate field based on currentField
          switch (_currentField) {
            case 'specification':
              specController.text = _lastWords;
              print('ProductEntry - Updated specification field: $_lastWords');
              break;
            case 'description':
              descriptionController.text = _lastWords;
              print('ProductEntry - Updated description field: $_lastWords');
              break;
            case 'name':
              nameController.text = _lastWords;
              print('ProductEntry - Updated name field: $_lastWords');
              break;
            case 'brand':
              brandController.text = _lastWords;
              print('ProductEntry - Updated brand field: $_lastWords');
              break;
          }

          // If it's a final result, keep the text and stop listening
          if (result.finalResult) {
            print('ProductEntry - Final result received, stopping listening');
            _isListening = false;
            _currentField = '';
          }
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
      _currentField = '';
      print('ProductEntry - Speech recognition error: $e');
    }
  }

  void stopListening() async {
    _isListening = false;
    _currentField = '';
    await _speech.stop();
  }

  void toggleListening(String fieldName) {
    print('ProductEntry - toggleListening called for field: $fieldName');
    print(
      'ProductEntry - Current state: isListening=$_isListening, currentField=$_currentField',
    );
    if (_isListening && _currentField == fieldName) {
      print('ProductEntry - Stopping listening for field: $fieldName');
      stopListening();
    } else {
      print('ProductEntry - Starting listening for field: $fieldName');
      startListening(fieldName);
    }
  }

  void cancelListening() async {
    _isListening = false;
    _currentField = '';
    await _speech.cancel();
  }

  void dispose() {
    nameController.dispose();
    brandController.dispose();
    priceController.dispose();
    minOrderQtyController.dispose();
    availableQtyController.dispose();
    specController.dispose();
    descriptionController.dispose();
    _speech.cancel(); // Cancel any ongoing speech recognition
  }

  // Check if "Other" is selected for category
  bool get isOtherCategorySelected => selectedCategory == 'Others';

  // Check if "Other" is selected for brand
  bool get isOtherBrandSelected => brandController.text == 'Other';
}

class AddProductProvider extends ChangeNotifier {
  // Form controllers
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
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
  bool _isDraftLoading = false;
  bool _isPostLoading = false;

  String? _errorMessage;
  String? _successMessage;
  String? _selectedCategory;
  final List<String> _selectedCategories = [];
  String? _selectedBrand;
  final List<String> _selectedBrands = [];
  String? _customCategory;
  String? _customBrand;
  final List<File> _productImages = [];

  // Dynamic list for multiple products
  final List<ProductEntry> _products = [ProductEntry()];

  // Available categories (fetched from API, names only for UI compatibility)
  final List<String> _availableCategories = [];
  bool _isLoadingCategories = false;
  // Map category name -> id (string) to resolve id when user selects by name
  final Map<String, String> _categoryNameToId = {};

  // Available brands
  final List<Brand> _availableBrands = [Brand(id: '0', name: 'Other')];

  bool _isLoadingBrands = false;

  // Subscription-based limits
  int _imageLimit = 0;
  int _unlimitedImages = 0;
  bool _isUnlimitedImages = false;
  int _totalProductLimit = 0;

  // Getters
  bool get isLoading => _isLoading;
  bool get isDraftLoading => _isDraftLoading;
  bool get isPostLoading => _isPostLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  String? get selectedCategory => _selectedCategory;
  List<String> get selectedCategories => _selectedCategories;
  List<String> get availableCategories => _availableCategories;
  bool get isLoadingCategories => _isLoadingCategories;
  Map<String, String> get categoryNameToId => _categoryNameToId;
  String? get selectedBrand => _selectedBrand;
  List<String> get selectedBrands => _selectedBrands;
  List<Brand> get availableBrands => _availableBrands;
  bool get isLoadingBrands => _isLoadingBrands;
  String? get customCategory => _customCategory;
  String? get customBrand => _customBrand;
  List<File> get productImages => _productImages;
  int get productCount => _products.length;
  List<ProductEntry> get products => _products;

  // Subscription limit getters
  int get imageLimit => _imageLimit;
  int get unlimitedImages => _unlimitedImages;
  bool get isUnlimitedImages => _isUnlimitedImages;
  int get totalProductLimit => _totalProductLimit;

  // Set category (single selection - for backward compatibility)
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

  // Load categories from API (same as RegisterProvider approach)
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

  // Add a new product entry
  void addProductEntry(BuildContext context) async {
    // Check subscription limits first
    final bool canAdd = await canAddMoreProducts();
    if (!canAdd) {
      _showProductLimitDialog(context);
      return;
    }

    if (_products.length < 10) {
      // Limit to 10 products
      _products.add(ProductEntry());
      notifyListeners();
    }
  }

  // Remove a product entry
  void removeProductEntry(int index) {
    if (index >= 0 && index < _products.length && _products.length > 1) {
      _products[index].dispose();
      _products.removeAt(index);
      notifyListeners();
    }
  }

  // Set category for specific product
  void setProductCategory(int productIndex, String category) {
    if (productIndex >= 0 && productIndex < _products.length) {
      _products[productIndex].selectedCategory = category;
      // Clear custom category if not "Other"
      if (category != 'Others') {
        _products[productIndex].customCategory = null;
      }
      // Fetch brands for this selected category (global brand list)
      _fetchBrandsForCategoryName(category);
      notifyListeners();
    }
  }

  // Set custom category for specific product
  void setProductCustomCategory(int productIndex, String customCategory) {
    if (productIndex >= 0 && productIndex < _products.length) {
      _products[productIndex].customCategory = customCategory;
      notifyListeners();
    }
  }

  // Set custom brand for specific product
  void setProductCustomBrand(int productIndex, String customBrand) {
    if (productIndex >= 0 && productIndex < _products.length) {
      _products[productIndex].customBrand = customBrand;
      // Ensure UI logic treats this as "Other" brand for this row
      if (customBrand.trim().isNotEmpty) {
        _products[productIndex].brandController.text = 'Other';
      }
      notifyListeners();
    }
  }

  // Toggle price display on details for specific product
  void toggleProductPriceDisplay(int productIndex) {
    if (productIndex >= 0 && productIndex < _products.length) {
      _products[productIndex].showPriceOnDetails =
          !_products[productIndex].showPriceOnDetails;
      notifyListeners();
    }
  }

  // Check if category is selected for specific product
  bool isProductCategorySelected(int productIndex, String category) {
    if (productIndex >= 0 && productIndex < _products.length) {
      print(
        'isProductCategorySelected192: ${_products[productIndex].selectedCategory}',
      );
      return _products[productIndex].selectedCategory == category;
    }
    print('isProductCategorySelected196: $isProductCategorySelected');
    return false;
  }

  // Manage images per product row with subscription-based limits
  void addProductImageForRow(int rowIndex, File image) {
    if (rowIndex < 0 || rowIndex >= _products.length) return;
    final entry = _products[rowIndex];

    // Check subscription-based limits
    if (!_isUnlimitedImages && entry.images.length >= _imageLimit) {
      _errorMessage =
          'Image limit reached. Maximum $_imageLimit images allowed per product.';
      notifyListeners();
      return;
    }

    entry.images.add(image);
    notifyListeners();
  }

  void removeProductImageForRow(int rowIndex, int imageIndex) {
    if (rowIndex < 0 || rowIndex >= _products.length) return;
    final entry = _products[rowIndex];
    if (imageIndex < 0 || imageIndex >= entry.images.length) return;
    entry.images.removeAt(imageIndex);
    notifyListeners();
  }

  void setMainImageForRow(int rowIndex, int imageIndex) {
    if (rowIndex < 0 || rowIndex >= _products.length) return;
    final entry = _products[rowIndex];
    if (imageIndex < 0 || imageIndex >= entry.images.length) return;
    final file = entry.images.removeAt(imageIndex);
    entry.images.insert(0, file);
    notifyListeners();
  }

  // Select single category (replaces previous selection)
  void selectCategory(String category) {
    print('selectCategory228: $category');
    _selectedCategories.clear();
    _selectedCategories.add(category);
    _selectedCategory =
        category; // Also update single category for backward compatibility

    // Clear custom category if not "Other"
    if (category != 'Others') {
      _customCategory = null;
    }

    // Fetch brands for this selected category
    _fetchBrandsForCategoryName(category);

    notifyListeners();
  }

  // Toggle category selection (single selection)
  void toggleCategory(String category) {
    print('toggleCategory244: $category');
    if (_selectedCategories.contains(category)) {
      // If already selected, deselect it
      _selectedCategories.clear();
      _selectedCategory = null;
    } else {
      // Select new category (replaces previous)
      _selectedCategories.clear();
      _selectedCategories.add(category);
      _selectedCategory = category;
    }
    notifyListeners();
  }

  // Check if category is selected
  bool isCategorySelected(String category) {
    print('isCategorySelected259: $category');
    return _selectedCategories.contains(category);
  }

  // Clear all selected categories
  void clearSelectedCategories() {
    print('clearSelectedCategories266');
    _selectedCategories.clear();
    _selectedCategory = null;
    notifyListeners();
  }

  // Brand selection methods
  void selectBrand(String brandName) {
    print('selectBrand274: $brandName');
    _selectedBrands.clear();

    final matchedBrand = _availableBrands.firstWhere(
      (b) => b.name.toLowerCase() == brandName.toLowerCase(),
      orElse: () => Brand(id: '0', name: brandName),
    );

    _selectedBrands.add(matchedBrand.name);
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
    print('loadBrandsForCategory294: $userId, $categoryId');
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

  // Toggle brand selection (single selection)
  void toggleBrand(String brandName) {
    print('toggleBrand318: $brandName');
    if (_selectedBrands.contains(brandName)) {
      _selectedBrands.clear();
      _selectedBrand = null;
      brandController.clear();
    } else {
      _selectedBrands.clear();
      _selectedBrands.add(brandName);
      _selectedBrand = brandName;
      brandController.text = brandName;
    }
    notifyListeners();
  }

  // Check if brand is selected
  bool isBrandSelected(String brand) {
    print('isBrandSelected336: $brand');
    return _selectedBrands.contains(brand);
  }

  // Clear all selected brands
  void clearSelectedBrands() {
    print('clearSelectedBrands342');
    _selectedBrands.clear();
    _selectedBrand = null;
    brandController.clear();
    notifyListeners();
  }

  // Set custom category
  void setCustomCategory(String customCategory) {
    print('setCustomCategory351: $customCategory');
    _customCategory = customCategory;
    notifyListeners();
  }

  // Set custom brand
  void setCustomBrand(String customBrand) {
    print('setCustomBrand358: $customBrand');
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

  // Check if "Other" is selected for category
  bool get isOtherCategorySelected {
    print('isOtherCategorySelected365');
    return _selectedCategories.contains('Others');
  }

  // Check if "Other" is selected for brand
  bool get isOtherBrandSelected => _selectedBrands.contains('Other');

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set draft loading state
  void setDraftLoading(bool loading) {
    _isDraftLoading = loading;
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

  // Save draft method (saves locally without API call)
  Future<bool> saveDraft(BuildContext context) async {
    setDraftLoading(true);
    clearError();

    try {
      final List<DraftProduct> draftProducts = [];
      final String baseId = 'draft_${DateTime.now().millisecondsSinceEpoch}';

      for (int i = 0; i < _products.length; i++) {
        final entry = _products[i];

        // Skip completely empty rows
        if (entry.nameController.text.trim().isEmpty &&
            entry.specController.text.trim().isEmpty &&
            entry.descriptionController.text.trim().isEmpty) {
          continue;
        }

        // Create draft product with unique ID for each product
        final draft = DraftProduct(
          id: '${baseId}_product_$i',
          name: entry.nameController.text.trim().isEmpty
              ? 'Draft Product ${i + 1}'
              : entry.nameController.text.trim(),
          selectedCategory: entry.selectedCategory,
          customCategory: entry.customCategory,
          customBrand: entry.customBrand,
          brandId: entry.brandId,
          brandText: entry.brandController.text.trim(),
          specification: entry.specController.text.trim(),
          description: entry.descriptionController.text.trim(),
          price: entry.priceController.text.trim(),
          minOrderQty: entry.minOrderQtyController.text.trim(),
          availableQty: entry.availableQtyController.text.trim(),
          showPriceOnDetails: entry.showPriceOnDetails,
          imagePaths: DraftStorage.filesToPaths(entry.images),
          savedAt: DateTime.now(),
        );

        draftProducts.add(draft);
      }

      if (draftProducts.isEmpty) {
        setError(
          'Please add at least some product information to save as draft.',
        );
        setDraftLoading(false);
        return false;
      }

      // Save all drafts as a batch
      final success = await DraftStorage.saveDraftBatch(draftProducts);

      if (!success) {
        setError('Failed to save drafts. Please try again.');
        setDraftLoading(false);
        return false;
      }

      setSuccess(
        '${draftProducts.length} product(s) saved as draft successfully! You can continue editing or publish later.',
      );
      setDraftLoading(false);
      return true;
    } catch (e) {
      setError('Failed to save draft. Please try again.');
      setDraftLoading(false);
      return false;
    }
  }

  // Add product method
  Future<bool> addProduct(BuildContext context) async {
    setPostLoading(true);
    clearError();

    try {
      // Check product limit before validation
      final String subscriptionDetailsJson =
          await AppLocalStorage.getUserSubscriptionDetails();
      if (subscriptionDetailsJson.isNotEmpty &&
          subscriptionDetailsJson != 'null') {
        final Map<String, dynamic> subscriptionDetails = jsonDecode(
          subscriptionDetailsJson,
        );
        final int subscriptionProductLimit =
            int.tryParse(
              subscriptionDetails['product_limit']?.toString() ?? '0',
            ) ??
            0;

        // If subscription has a product limit (not unlimited)
        if (subscriptionProductLimit > 0) {
          if (_totalProductLimit >= subscriptionProductLimit) {
            _showProductLimitDialog(context);
            setPostLoading(false);
            return false;
          }
        }
      }

      bool hasValidationErrors = false;

      // Validate all product rows and set visual states
      for (int i = 0; i < _products.length; i++) {
        final entry = _products[i];
        final String selectedCat = entry.selectedCategory ?? '';

        // Reset validation states
        entry.isCategoryValid = true;
        entry.isNameValid = true;
        entry.isSpecValid = true;
        entry.isDescriptionValid = true;
        entry.isPriceValid = true;
        entry.isQuantityValid = true;
        entry.isMinOrderValid = true;
        entry.isImageValid = true;

        // Validate category
        if (selectedCat.isEmpty) {
          entry.isCategoryValid = false;
          hasValidationErrors = true;
        } else if (selectedCat == 'Others') {
          if ((entry.customCategory ?? '').trim().isEmpty) {
            entry.isCategoryValid = false;
            hasValidationErrors = true;
          }
        } else {
          final String? categoryIdCandidate = _categoryNameToId[selectedCat];
          if (categoryIdCandidate == null || categoryIdCandidate.isEmpty) {
            entry.isCategoryValid = false;
            hasValidationErrors = true;
          }
        }

        // Validate images
        if (entry.images.isEmpty) {
          entry.isImageValid = false;
          hasValidationErrors = true;
        }

        // Validate product name
        if (entry.nameController.text.trim().isEmpty) {
          entry.isNameValid = false;
          hasValidationErrors = true;
        }

        // Validate specification
        if (entry.specController.text.trim().isEmpty) {
          entry.isSpecValid = false;
          hasValidationErrors = true;
        }

        // Validate description
        if (entry.descriptionController.text.trim().isEmpty) {
          entry.isDescriptionValid = false;
          hasValidationErrors = true;
        }

        // Validate price
        final String priceText = entry.priceController.text.trim();
        final int? priceVal = int.tryParse(priceText);
        if (priceText.isEmpty || priceVal == null || priceVal <= 0) {
          entry.isPriceValid = false;
          hasValidationErrors = true;
        }

        // Validate quantity
        final String qtyText = entry.availableQtyController.text.trim();
        final int? qtyVal = int.tryParse(qtyText);
        if (qtyText.isEmpty || qtyVal == null || qtyVal <= 0) {
          entry.isQuantityValid = false;
          hasValidationErrors = true;
        }

        // Validate minimum order quantity
        final String minOrderText = entry.minOrderQtyController.text.trim();
        final int? minOrderVal = int.tryParse(minOrderText);
        if (minOrderText.isEmpty || minOrderVal == null || minOrderVal <= 0) {
          entry.isMinOrderValid = false;
          hasValidationErrors = true;
        }
      }

      if (hasValidationErrors) {
        notifyListeners();
        setPostLoading(false);
        return false;
      }

      // Build products payload from entries
      final List<Map<String, dynamic>> productsPayload = [];
      final Map<int, List<String>> imagesMap = {};

      // Resolve approve status from stored user data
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

      for (int i = 0; i < _products.length; i++) {
        final entry = _products[i];
        // Skip empty rows
        if ((entry.nameController.text).trim().isEmpty) continue;

        // Resolve category_id
        String resolvedCategoryId = '0';
        final String selectedCat = entry.selectedCategory ?? '';
        if (selectedCat == 'Others') {
          print('Other Category Resolved 526: $selectedCat');
          // Create category first
          final String name = (entry.customCategory ?? '').trim();
          if (name.isNotEmpty) {
            try {
              resolvedCategoryId = await AppProductApi.addCategoryReturnId(
                name,
              );
              print('Other Category Resolved 531: $resolvedCategoryId');
              if (resolvedCategoryId.toString().isEmpty) {
                setError(
                  'Row ${i + 1}: Failed to create category. Please try again.',
                );
                setLoading(false);
                return false;
              }
            } catch (e) {
              setError('Row ${i + 1}: Failed to create category. $e');

              setLoading(false);
              return false;
            }
          }
        } else {
          final String? mapped = _categoryNameToId[selectedCat];
          print('Other Category Resolved 535: $mapped');
          resolvedCategoryId = mapped ?? '0';
        }

        // Resolve brand_id (optional). If "Other" and custom provided, create it
        // Brand is optional, default to 0 if not selected
        int resolvedBrandId = 0;
        final String brandText = entry.brandController.text.trim();
        final bool otherSelected =
            brandText.toLowerCase() == 'other' ||
            entry.isOtherBrandSelected ||
            isOtherBrandSelected;

        final bool hasCustomBrand = (entry.customBrand ?? '').trim().isNotEmpty;

        if (!otherSelected && !hasCustomBrand) {
          // If a brand was selected from the dropdown, we should already have its id
          if ((entry.brandId ?? '').isNotEmpty) {
            resolvedBrandId = int.tryParse(entry.brandId!) ?? 0;
            print(
              'Brand id from selection: ${entry.brandId} -> $resolvedBrandId',
            );
          } else if (brandText.isNotEmpty) {
            // Backward compatibility: try to parse text as id
            resolvedBrandId = int.tryParse(brandText) ?? 0;
            print('Brand parsed id (fallback): $resolvedBrandId');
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
                  entry.brandId = matchedByName.id;
                  print('Brand id resolved by name: $resolvedBrandId');
                }
              } catch (_) {}
            }
          }
          // If brandText is empty, resolvedBrandId remains 0 (no brand selected)
        } else {
          final String custom = (entry.customBrand ?? '').trim();
          if (custom.isNotEmpty && resolvedCategoryId != '0') {
            try {
              final String id = await AppProductApi.addBrandReturnId(
                categoryId: resolvedCategoryId,
                brandName: custom,
              );
              resolvedBrandId = int.tryParse(id) ?? 0;
              print('Other Brand Resolved (created) id: $resolvedBrandId');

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
                    entry.brandId = matched.id;
                    entry.brandController.text = matched.name;
                    print('Other Brand Fallback matched id: $resolvedBrandId');
                    break;
                  }
                  attempts++;
                  if (attempts < 3) {
                    await Future.delayed(const Duration(milliseconds: 400));
                  }
                }
              }
            } catch (e) {
              setError('Row ${i + 1}: Failed to create brand. $e');
              setLoading(false);
              return false;
            }
          } else {
            // If Other selected but no custom provided, keep brand id as 0
            print(
              'Other Brand selected but custom brand empty or category unresolved',
            );
          }
        }

        final Map<String, dynamic> productMap = {
          'product_name': entry.nameController.text.trim(),
          'category_id': int.tryParse(resolvedCategoryId) ?? 0,
          'specification': entry.specController.text.trim(),
          'product_description': entry.descriptionController.text.trim(),
          'price': int.tryParse(entry.priceController.text.trim()) ?? 0,
          'quantity':
              int.tryParse(entry.minOrderQtyController.text.trim()) ?? 0,
          'avg_quantity':
              int.tryParse(entry.availableQtyController.text.trim()) ?? 0,
          'user_id': int.tryParse(userId) ?? 0,
          'brand_id': resolvedBrandId, // Allow 0 if no brand selected
          'price_status': entry.showPriceOnDetails
              ? 1
              : 0, // 1 for show price, 0 for hide
        };

        productsPayload.add(productMap);

        // Collect image file paths
        imagesMap[i] = entry.images.map((f) => f.path).toList();
      }

      if (productsPayload.isEmpty) {
        setError('Please add at least one product.');
        setPostLoading(false);
        return false;
      }

      final ok = await AppProductApi.addProducts(
        products: productsPayload,
        imageFilePathsByProduct: imagesMap,
        approveStatus: approveStatus,
      );

      if (!ok) {
        setError('Failed to add product. Please try again.');
        setPostLoading(false);
        return false;
      }

      setSuccess('Product added successfully!');

      // Clear current product drafts after successful posting
      await _clearCurrentProductDrafts();

      setPostLoading(false);
      return true;
    } catch (e) {
      setError('Failed to add product. Please try again.');
      setPostLoading(false);
      return false;
    }
  }

  // Clear form
  void clearForm() {
    productNameController.clear();
    descriptionController.clear();
    priceController.clear();
    stockController.clear();
    brandController.clear();
    specificationController.clear();
    availableQtyController.clear();
    minOrderQtyController.clear();
    customCategoryController.clear();
    customBrandController.clear();
    _selectedCategory = null;
    _selectedCategories.clear();
    _selectedBrand = null;
    _selectedBrands.clear();
    _customCategory = null;
    _customBrand = null;
    _productImages.clear();
    _errorMessage = null;
    _successMessage = null;
    // Clear multi-product entries
    for (final entry in _products) {
      entry.dispose();
    }
    _products.clear();
    _products.add(ProductEntry()); // Always keep at least one product
    notifyListeners();
  }

  @override
  void dispose() {
    productNameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    stockController.dispose();
    brandController.dispose();
    specificationController.dispose();
    availableQtyController.dispose();
    minOrderQtyController.dispose();
    customCategoryController.dispose();
    customBrandController.dispose();
    for (final entry in _products) {
      entry.dispose();
    }
    super.dispose();
  }

  void setProductImageFile(File selectedImage) {}

  // Load subscription details and set image limits
  Future<void> loadSubscriptionLimits() async {
    final String productLimit = await AppLocalStorage.getUserProductLimit();
    print('Product Limit: $productLimit');
    _totalProductLimit = int.tryParse(productLimit) ?? 0;
    print('Total Product Limit: $_totalProductLimit');

    try {
      final String subscriptionDetailsJson =
          await AppLocalStorage.getUserSubscriptionDetails();
      if (subscriptionDetailsJson.isNotEmpty &&
          subscriptionDetailsJson != 'null') {
        final Map<String, dynamic> subscriptionDetails = jsonDecode(
          subscriptionDetailsJson,
        );
        print('Subscription Details: $subscriptionDetails');
        print('Subscription Details: ${subscriptionDetails["product_limit"]}');
        _imageLimit =
            int.tryParse(
              subscriptionDetails['image_limit']?.toString() ?? '0',
            ) ??
            0;
        _unlimitedImages =
            int.tryParse(
              subscriptionDetails['unlimited_images']?.toString() ?? '0',
            ) ??
            0;

        // Determine if images are unlimited based on plan type
        // If image_limit is 0, it means unlimited regardless of unlimited_images value
        // If image_limit > 0, check unlimited_images flag
        if (_imageLimit == 0) {
          _isUnlimitedImages = true; // No limit set, means unlimited
        } else {
          // For plans with specific limits, check the unlimited flag
          _isUnlimitedImages = _unlimitedImages == 1;
        }

        print(
          "Subscription Image Limits - Limit: $_imageLimit, Unlimited: $_unlimitedImages, IsUnlimited: $_isUnlimitedImages",
        );
      } else {
        // Default to unlimited for backward compatibility
        _isUnlimitedImages = true;
        _imageLimit = 0;
        _unlimitedImages = 0;
        print("No subscription details found, defaulting to unlimited images");
      }
    } catch (e) {
      print('Error loading subscription limits: $e');
      // Default to unlimited on error
      _isUnlimitedImages = true;
      _imageLimit = 0;
      _unlimitedImages = 0;
    }
  }

  // Add multiple images with subscription-based limits
  void addProductImage(File image) {
    if (_isUnlimitedImages || _productImages.length < _imageLimit) {
      _productImages.add(image);
      notifyListeners();
    } else {
      // Show error message about image limit
      _errorMessage =
          'Image limit reached. Maximum $_imageLimit images allowed.';
      notifyListeners();
    }
  }

  // Remove specific image
  void removeProductImage(int index) {
    if (index >= 0 && index < _productImages.length) {
      _productImages.removeAt(index);
      notifyListeners();
    }
  }

  // Clear all images
  void clearAllImages() {
    _productImages.clear();
    notifyListeners();
  }

  // Check if can add more images
  bool get canAddMoreImages => _productImages.length < 10;

  // Check if user can add more products based on subscription limits
  Future<bool> canAddMoreProducts() async {
    try {
      final String subscriptionDetailsJson =
          await AppLocalStorage.getUserSubscriptionDetails();
      if (subscriptionDetailsJson.isNotEmpty &&
          subscriptionDetailsJson != 'null') {
        final Map<String, dynamic> subscriptionDetails = jsonDecode(
          subscriptionDetailsJson,
        );
        final int subscriptionProductLimit =
            int.tryParse(
              subscriptionDetails['product_limit']?.toString() ?? '0',
            ) ??
            0;

        // If subscription has a product limit (not unlimited)
        if (subscriptionProductLimit > 0) {
          return _totalProductLimit < subscriptionProductLimit;
        }
      }
      // If no subscription details or unlimited, allow adding products
      return true;
    } catch (e) {
      print('Error checking product limit: $e');
      // On error, allow adding products
      return true;
    }
  }

  // Load draft products from local storage
  Future<void> loadDrafts() async {
    try {
      final drafts = await DraftStorage.getAllDrafts();
      if (drafts.isNotEmpty) {
        // Clear current products
        for (final entry in _products) {
          entry.dispose();
        }
        _products.clear();

        // Load draft products
        for (final draft in drafts) {
          final entry = ProductEntry();
          entry.nameController.text = draft.name;
          entry.selectedCategory = draft.selectedCategory;
          entry.customCategory = draft.customCategory;
          entry.customBrand = draft.customBrand;
          entry.brandId = draft.brandId;
          entry.brandController.text = draft.brandText;
          entry.specController.text = draft.specification;
          entry.descriptionController.text = draft.description;
          entry.priceController.text = draft.price;
          entry.minOrderQtyController.text = draft.minOrderQty;
          entry.availableQtyController.text = draft.availableQty;
          entry.showPriceOnDetails = draft.showPriceOnDetails;

          // Load images if they still exist
          final imageFiles = DraftStorage.pathsToFiles(draft.imagePaths);
          entry.images.addAll(imageFiles);

          _products.add(entry);
        }
        notifyListeners();
      }
    } catch (e) {
      print('Error loading drafts: $e');
    }
  }

  // Load a specific draft by ID
  Future<bool> loadDraftById(String draftId) async {
    try {
      final draft = await DraftStorage.getDraftById(draftId);
      if (draft != null) {
        // Clear current products
        for (final entry in _products) {
          entry.dispose();
        }
        _products.clear();

        // Load the specific draft
        final entry = ProductEntry();
        entry.nameController.text = draft.name;
        entry.selectedCategory = draft.selectedCategory;
        entry.customCategory = draft.customCategory;
        entry.customBrand = draft.customBrand;
        entry.brandId = draft.brandId;
        entry.brandController.text = draft.brandText;
        entry.specController.text = draft.specification;
        entry.descriptionController.text = draft.description;
        entry.priceController.text = draft.price;
        entry.minOrderQtyController.text = draft.minOrderQty;
        entry.availableQtyController.text = draft.availableQty;
        entry.showPriceOnDetails = draft.showPriceOnDetails;

        // Load images if they still exist
        final imageFiles = DraftStorage.pathsToFiles(draft.imagePaths);
        entry.images.addAll(imageFiles);

        _products.add(entry);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Error loading draft by ID: $e');
      return false;
    }
  }

  // Get all saved drafts
  Future<List<DraftProduct>> getAllDrafts() async {
    return await DraftStorage.getAllDrafts();
  }

  // Delete a draft by ID
  Future<bool> deleteDraft(String draftId) async {
    try {
      final success = await DraftStorage.deleteDraft(draftId);
      if (success) {
        notifyListeners();
      }
      return success;
    } catch (e) {
      print('Error deleting draft: $e');
      return false;
    }
  }

  // Clear all drafts
  Future<bool> clearAllDrafts() async {
    try {
      final success = await DraftStorage.clearAllDrafts();
      if (success) {
        // Also clear current products
        for (final entry in _products) {
          entry.dispose();
        }
        _products.clear();
        _products.add(ProductEntry()); // Always keep at least one
        notifyListeners();
      }
      return success;
    } catch (e) {
      print('Error clearing drafts: $e');
      return false;
    }
  }

  // Auto-save current work (called periodically)
  Future<void> autoSaveCurrentWork() async {
    setDraftLoading(true);
    try {
      final List<DraftProduct> currentDrafts = [];

      for (int i = 0; i < _products.length; i++) {
        final entry = _products[i];

        // Only save non-empty entries
        if (entry.nameController.text.trim().isNotEmpty ||
            entry.specController.text.trim().isNotEmpty ||
            entry.descriptionController.text.trim().isNotEmpty) {
          final draft = DraftProduct(
            id: 'autosave_${DateTime.now().millisecondsSinceEpoch}_${i}_${entry.images.length}',
            name: entry.nameController.text.trim().isEmpty
                ? 'Auto-saved Product ${i + 1}'
                : entry.nameController.text.trim(),
            selectedCategory: entry.selectedCategory,
            customCategory: entry.customCategory,
            customBrand: entry.customBrand,
            brandId: entry.brandId,
            brandText: entry.brandController.text.trim(),
            specification: entry.specController.text.trim(),
            description: entry.descriptionController.text.trim(),
            price: entry.priceController.text.trim(),
            minOrderQty: entry.minOrderQtyController.text.trim(),
            availableQty: entry.availableQtyController.text.trim(),
            showPriceOnDetails: entry.showPriceOnDetails,
            imagePaths: DraftStorage.filesToPaths(entry.images),
            savedAt: DateTime.now(),
          );

          currentDrafts.add(draft);
        }
      }

      if (currentDrafts.isNotEmpty) {
        await DraftStorage.saveCurrentDraft(currentDrafts);
      }
    } catch (e) {
      print('Error auto-saving current work: $e');
    } finally {
      setDraftLoading(false);
    }
  }

  // Load auto-saved work
  Future<void> loadAutoSavedWork() async {
    try {
      final drafts = await DraftStorage.loadCurrentDraft();
      if (drafts.isNotEmpty) {
        // Clear current products
        for (final entry in _products) {
          entry.dispose();
        }
        _products.clear();

        // Load auto-saved products
        for (final draft in drafts) {
          final entry = ProductEntry();
          entry.nameController.text = draft.name;
          entry.selectedCategory = draft.selectedCategory;
          entry.customCategory = draft.customCategory;
          entry.customBrand = draft.customBrand;
          entry.brandId = draft.brandId;
          entry.brandController.text = draft.brandText;
          entry.specController.text = draft.specification;
          entry.descriptionController.text = draft.description;
          entry.priceController.text = draft.price;
          entry.minOrderQtyController.text = draft.minOrderQty;
          entry.availableQtyController.text = draft.availableQty;
          entry.showPriceOnDetails = draft.showPriceOnDetails;

          // Load images if they still exist
          final imageFiles = DraftStorage.pathsToFiles(draft.imagePaths);
          entry.images.addAll(imageFiles);

          _products.add(entry);
        }
        notifyListeners();
      }
    } catch (e) {
      print('Error loading auto-saved work: $e');
    }
  }

  // Clear drafts that match current product data
  Future<void> _clearCurrentProductDrafts() async {
    try {
      final allDrafts = await DraftStorage.getAllDrafts();
      final currentProductNames = _products
          .where((entry) => entry.nameController.text.trim().isNotEmpty)
          .map((entry) => entry.nameController.text.trim())
          .toList();

      // Find drafts that match current product names
      final draftsToRemove = allDrafts.where((draft) {
        return currentProductNames.contains(draft.name) ||
            draft.name.startsWith('Draft Product') ||
            draft.name.startsWith('Auto-saved Product');
      }).toList();

      // Remove matching drafts
      for (final draft in draftsToRemove) {
        await DraftStorage.deleteDraft(draft.id);
      }

      // Also clear auto-saved work
      await DraftStorage.clearCurrentDraft();

      print(
        'Cleared ${draftsToRemove.length} draft(s) after successful posting',
      );
    } catch (e) {
      print('Error clearing current product drafts: $e');
    }
  }

  // Additional controllers for edit screen
  final TextEditingController modelController = TextEditingController();
  final TextEditingController conditionController = TextEditingController();

  final TextEditingController warrantyController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();

  // Show product limit dialog
  void _showProductLimitDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
              const SizedBox(width: 12),
              const Text(
                'Product Limit Reached',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'You have reached your product limit for the current subscription plan.',
                style: TextStyle(fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.blue.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Upgrade your subscription plan to add more products and unlock additional features.',
                        style: TextStyle(fontSize: 14, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'Cancel',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate to subscription screen
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Ok',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }
}
