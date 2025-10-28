import 'package:TechXChange/app/utilities/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'dart:convert';
import '../utilities/app_localstorage.dart';
import '../utilities/app_languages.dart';
import 'package:http/http.dart' as http;
import '../utilities/app_api_url.dart';
import '../utilities/app_routes.dart';
import 'category_provider.dart';

class EditProfileProvider extends ChangeNotifier {
  // Form controllers
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController businessNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController businessLocationController =
      TextEditingController();
  final TextEditingController websiteController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController phoneCodeController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // State variables
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isEditable = false;
  String? _errorMessage;
  String? _successMessage;

  // Field-specific editability
  final bool _isBusinessTypeEditable = false; // Business Type is never editable

  // Business type, dealing with, and categories
  List<String> _selectedBusinessTypes = [];
  String _selectedDealingWith = 'Desktops';
  List<String> _selectedCategories = [];

  // Location data
  double? _selectedLatitude;
  double? _selectedLongitude;
  String _selectedLocationName = '';

  // Profile image
  String? _profileImagePath;
  File? _profileImageFile;
  bool _isImageLoading = false;

  // Available business types
  final List<String> _businessTypes = [
    'Importer',
    'Trader',
    'Retailer',
    'Other',
  ];

  // Available dealing with options
  final List<String> _dealingWithOptions = [
    'Desktops',
    'Laptops',
    'Servers',
    'Software',
    'Mobile',
    'Mobile Accessories',
    'Spare Parts',
    'Tablets',
    'Macbooks',
    'CPUs',
    'Hard Disks',
    'Memory',
    'Monitors',
    'Printers',
    'Scanners',
    'Networking',
  ];

  // Available categories
  final List<String> _availableCategories = [
    'Desktops',
    'Laptops',
    'Servers',
    'Software',
    'Mobile',
    'Mobile Accessories',
    'Spare Parts',
    'Tablets',
    'Macbooks',
    'CPUs',
    'Hard Disks',
    'Memory',
    'Monitors',
    'Printers',
    'Scanners',
    'Networking',
  ];

  // Getters
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isImageLoading => _isImageLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get isEditable => _isEditable;
  bool get isBusinessTypeEditable => _isBusinessTypeEditable;
  List<String> get selectedBusinessTypes => _selectedBusinessTypes;
  String get selectedDealingWith => _selectedDealingWith;
  List<String> get selectedCategories => _selectedCategories;
  List<String> get businessTypes => _businessTypes;
  List<String> get dealingWithOptions => _dealingWithOptions;
  List<String> get availableCategories => _availableCategories;
  double? get selectedLatitude => _selectedLatitude;
  double? get selectedLongitude => _selectedLongitude;
  String get selectedLocationName => _selectedLocationName;
  String? get profileImagePath => _profileImagePath;
  File? get profileImageFile => _profileImageFile;

  // Initialize with current user data
  Future<void> initializeWithCurrentData() async {
    final String raw = await AppLocalStorage.getUserData();

    final dynamic userData = jsonDecode(raw);
    final dynamic userDetails = userData['userDataArray'];
    print("User Details :$userDetails");

    ownerNameController.text =
        userDetails['ownername']?.toString() ?? AppLanguages.notAvailable;
    emailController.text =
        userDetails['email']?.toString() ?? AppLanguages.notAvailable;
    phoneController.text = userDetails['mobile']?.toString() ?? '';

    phoneCodeController.text = userDetails['phone_code'].toString();

    businessNameController.text =
        userDetails['business_name']?.toString() ?? AppLanguages.notAvailable;
    addressController.text =
        userDetails['address']?.toString() ?? AppLanguages.notAvailable;
    businessLocationController.text =
        userDetails['business_location']?.toString() ??
        AppLanguages.notAvailable;
    websiteController.text = userDetails['website']?.toString() ?? '';
    descriptionController.text = userDetails['description']?.toString() ?? '';

    // Business type conversion - support comma separated values like "1,2"
    _selectedBusinessTypes = [];
    final String businessTypeStr =
        userDetails['business_type']?.toString() ?? '';
    if (businessTypeStr.isNotEmpty) {
      final List<String> typeIds = businessTypeStr
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      for (final String idStr in typeIds) {
        final int? id = int.tryParse(idStr);
        if (id == null) continue;
        switch (id) {
          case 1:
            _selectedBusinessTypes.add('Importer');
            break;
          case 2:
            _selectedBusinessTypes.add('Trader');
            break;
          case 3:
            _selectedBusinessTypes.add('Retailer');
            break;
          default:
            // ignore unknown
            break;
        }
      }
      // Ensure unique and valid values only
      _selectedBusinessTypes = _selectedBusinessTypes
          .where((t) => _businessTypes.contains(t))
          .toSet()
          .toList();
    }

    // Dealing with categories: accept list or string like ["Mobile","Laptops"]
    _selectedCategories = [];
    final dynamic dealingWithData = userDetails['dealing_id'];
    if (dealingWithData != null) {
      if (dealingWithData is List) {
        _selectedCategories = dealingWithData.map((e) => e.toString()).toList();
      } else if (dealingWithData is String) {
        final String cleanData = dealingWithData
            .replaceAll('[', '')
            .replaceAll(']', '')
            .replaceAll('"', '');
        _selectedCategories = cleanData
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      // Keep server-provided values as-is so UI can display exactly what backend returns
    }

    // For convenience, derive a primary dealing-with when available
    _selectedDealingWith = _selectedCategories.isNotEmpty
        ? _selectedCategories.first
        : 'Desktops';

    // Location data if present
    if (userDetails['latitude'] != null && userDetails['longitude'] != null) {
      _selectedLatitude = double.tryParse(userDetails['latitude'].toString());
      _selectedLongitude = double.tryParse(userDetails['longitude'].toString());
      _selectedLocationName =
          userDetails['business_location']?.toString() ?? '';
    }

    // Profile image if available (path or url string)
    if (userDetails['image'] != null && userDetails['image'] != 'null') {
      _profileImagePath = userDetails['image'].toString();
    }

    notifyListeners();
  }

  // Edit mode
  void toggleEditMode() {
    _isEditable = !_isEditable;
    notifyListeners();
  }

  // Business type selection (multi)
  void toggleBusinessType(String type) {
    if (_selectedBusinessTypes.contains(type)) {
      _selectedBusinessTypes.remove(type);
    } else {
      _selectedBusinessTypes.add(type);
    }
    notifyListeners();
  }

  void addBusinessType(String type) {
    if (!_selectedBusinessTypes.contains(type)) {
      _selectedBusinessTypes.add(type);
      notifyListeners();
    }
  }

  void removeBusinessType(String type) {
    _selectedBusinessTypes.remove(type);
    notifyListeners();
  }

  // Dealing with selection
  void setDealingWith(String dealingWith) {
    _selectedDealingWith = dealingWith;
    notifyListeners();
  }

  // Category selection
  void toggleCategory(String category) {
    if (_selectedCategories.contains(category)) {
      _selectedCategories.remove(category);
    } else {
      _selectedCategories.add(category);
    }
    notifyListeners();
  }

  // Add category
  void addCategory(String category) {
    if (!_selectedCategories.contains(category)) {
      _selectedCategories.add(category);
      notifyListeners();
    }
  }

  // Remove category
  void removeCategory(String category) {
    _selectedCategories.remove(category);
    notifyListeners();
  }

  // Get category ID by name from CategoryProvider
  String? getCategoryIdByName(
    String categoryName,
    CategoryProvider? categoryProvider,
  ) {
    if (categoryProvider == null ||
        categoryProvider.availableCategories.isEmpty) {
      return null;
    }

    try {
      final match = categoryProvider.availableCategories.firstWhere(
        (category) =>
            (category['name']?.toString().toLowerCase() ?? '') ==
            categoryName.toLowerCase(),
        orElse: () => <String, dynamic>{},
      );

      return match['id']?.toString();
    } catch (e) {
      print('Error finding category ID for "$categoryName": $e');
      return null;
    }
  }

  // Location selection
  void setLocation(double latitude, double longitude, String locationName) {
    _selectedLatitude = latitude;
    _selectedLongitude = longitude;
    _selectedLocationName = locationName;
    businessLocationController.text = locationName;
    notifyListeners();
  }

  // Use current location
  Future<void> useCurrentLocation() async {
    setLoading(true);
    clearError();

    try {
      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setError("Location permissions are denied");
          setLoading(false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setError(
          "Location permissions are permanently denied. Please enable them in settings.",
        );
        setLoading(false);
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      _selectedLatitude = position.latitude;
      _selectedLongitude = position.longitude;

      // Optional: Convert coordinates to an address using a geocoding package
      _selectedLocationName =
          "Lat: ${position.latitude}, Lng: ${position.longitude}";

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        _selectedLocationName = [
          place.name,
          place.subLocality,
          place.locality,
          place.administrativeArea,
          place.country,
        ].where((e) => e != null && e.isNotEmpty).join(', ');

        businessLocationController.text = _selectedLocationName;
      } else {
        _selectedLocationName =
            'Lat: ${position.latitude}, Lng: ${position.longitude}';
        businessLocationController.text = _selectedLocationName;
      }
      print("Location : ${businessLocationController.text}");
      setLoading(false);
    } catch (e) {
      setError('Failed to get current location: $e');
      setLoading(false);
    }
  }

  // Profile image selection
  Future<void> selectProfileImageFromCamera() async {
    _isImageLoading = true;
    notifyListeners();

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        _profileImageFile = File(image.path);
        _profileImagePath = image.path;
        _isImageLoading = false;
        notifyListeners();
      } else {
        _isImageLoading = false;
        notifyListeners();
      }
    } catch (e) {
      setError('Failed to capture image. Please try again.');
      _isImageLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectProfileImageFromGallery() async {
    _isImageLoading = true;
    notifyListeners();

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        _profileImageFile = File(image.path);
        _profileImagePath = image.path;
        _isImageLoading = false;
        notifyListeners();
      } else {
        _isImageLoading = false;
        notifyListeners();
      }
    } catch (e) {
      setError('Failed to select image. Please try again.');
      _isImageLoading = false;
      notifyListeners();
    }
  }

  // Set profile image file directly
  void setProfileImageFile(File imageFile) {
    print('Setting profile image file: ${imageFile.path}');
    _profileImageFile = imageFile;
    _profileImagePath = imageFile.path;
    notifyListeners();
    print('Profile image file set successfully');
  }

  // Remove profile image
  void removeProfileImage() {
    _profileImagePath = null;
    _profileImageFile = null;
    notifyListeners();
  }

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set saving state
  void setSaving(bool saving) {
    _isSaving = saving;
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

  // Validation methods
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your name';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your phone number';
    }
    if (value.trim().length < 10) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  String? validateBusinessName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your business name';
    }
    if (value.trim().length < 2) {
      return 'Business name must be at least 2 characters';
    }
    return null;
  }

  String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your address';
    }
    return null;
  }

  String? validateWebsite(String? value) {
    if (value != null && value.trim().isNotEmpty) {
      if (!RegExp(
        r'^https?:\/\/[\w\-]+(\.[\w\-]+)+([\w\-\.,@?^=%&:/~\+#]*[\w\-\@?^=%&/~\+#])?$',
      ).hasMatch(value.trim())) {
        return 'Please enter a valid website URL';
      }
    }
    return null;
  }

  // Save profile
  Future<bool> saveProfile(BuildContext context) async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    if (_selectedCategories.isEmpty) {
      setError('Please select at least one business category');
      return false;
    }

    setSaving(true);
    clearError();

    try {
      // Map business types to ids (1 Importer, 2 Trader, 3 Retailer)
      int businessTypeId = 1;
      if (_selectedBusinessTypes.contains('Trader')) businessTypeId = 2;
      if (_selectedBusinessTypes.contains('Retailer')) businessTypeId = 3;

      // Map selected category NAMES -> IDs using CategoryProvider if available
      CategoryProvider? categoryProvider;
      try {
        categoryProvider = Provider.of<CategoryProvider>(
          context,
          listen: false,
        );
        print('🔍 Successfully accessed CategoryProvider from context');
      } catch (e) {
        print('❌ Failed to access CategoryProvider from context: $e');
        print('🔄 Creating new CategoryProvider instance...');
        categoryProvider = CategoryProvider();
        await categoryProvider.loadCategories();
        print('✅ Created new CategoryProvider and loaded categories');
      }

      print('🔍 Selected categories: $_selectedCategories');
      print(
        '📊 CategoryProvider available categories: ${categoryProvider.availableCategories.length}',
      );
      print('🔍 Context mounted: ${context.mounted}');

      final List<String> categoryIds = <String>[];

      // Ensure CategoryProvider has loaded categories
      if (categoryProvider.availableCategories.isEmpty) {
        print('🔄 CategoryProvider categories not loaded, loading now...');
        await categoryProvider.loadCategories();
        print(
          '✅ After loading, categories count: ${categoryProvider.availableCategories.length}',
        );
      }

      if (categoryProvider.availableCategories.isNotEmpty) {
        for (final selectedName in _selectedCategories) {
          final categoryId = getCategoryIdByName(
            selectedName,
            categoryProvider,
          );
          if (categoryId != null && categoryId.isNotEmpty) {
            categoryIds.add(categoryId);
            print('Mapped "$selectedName" to ID: $categoryId');
          } else {
            print('Warning: Could not find ID for category "$selectedName"');
          }
        }
      } else {
        print(
          'Warning: CategoryProvider not available or no categories loaded',
        );
      }

      // If no category IDs were found, try a fallback mapping
      if (categoryIds.isEmpty) {
        print('⚠️ No category IDs found, trying fallback mapping...');

        // Fallback: Create a simple mapping for common categories
        final Map<String, String> fallbackMapping = {
          'mobile': '1',
          'desktops': '2',
          'laptops': '3',
          'tablets': '4',
          'processors': '5',
          'r.a.m': '6',
          'hard disk': '7',
          'hard disks': '7',
          'monitors': '8',
          'printers': '9',
          'scanners': '10',
          'networking': '11',
          'software': '12',
          'servers': '13',
          'mobile accessories': '14',
          'spare parts': '15',
          'macbooks': '16',
          'cpus': '17',
          'memory': '18',
        };

        for (final selectedName in _selectedCategories) {
          final lowerName = selectedName.toLowerCase().trim();
          final mappedId = fallbackMapping[lowerName];
          if (mappedId != null) {
            categoryIds.add(mappedId);
            print('🔄 Fallback mapped "$selectedName" to ID: $mappedId');
          } else {
            print('❌ No fallback mapping found for "$selectedName"');
          }
        }

        // If still no IDs, use a default
        if (categoryIds.isEmpty) {
          print('⚠️ No fallback mapping found, using default category ID: 1');
          categoryIds.add('1');
        }
      }

      final String categoryIdsCsv = categoryIds.join(',');
      print('Final category IDs to send: $categoryIdsCsv');
      print("Edit Profile Api Calling..............");
      final uri = Uri.parse(AppApiUrl.editProfile);
      final request = http.MultipartRequest('POST', uri);

      // ✅ Add headers here
      final String token = await AppLocalStorage.getUserToken();
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Required text fields
      request.fields['owner_name'] = ownerNameController.text.trim();
      request.fields['email'] = emailController.text.trim();
      request.fields['business_name'] = businessNameController.text.trim();
      request.fields['address'] = addressController.text.trim();
      request.fields['business_location'] = businessLocationController.text
          .trim();
      request.fields['business_type'] = businessTypeId.toString();
      request.fields['category_ids'] = categoryIdsCsv;

      // Phone info (strip +)
      final phone = phoneController.text.trim();
      request.fields['mobile'] = phone;
      request.fields['phone_code'] = phoneCodeController.text.toString();
      request.fields['latitude'] = (_selectedLatitude ?? 0).toString();
      request.fields['longitude'] = (_selectedLongitude ?? 0).toString();
      print("Phone number :- ");

      // user_id from local storage if present
      try {
        final String raw = await AppLocalStorage.getUserData();
        if (raw.isNotEmpty) {
          final dynamic userData = jsonDecode(raw);
          final dynamic userDetails = userData['userDataArray'];
          final String userId = userDetails['user_id']?.toString() ?? '';
          if (userId.isNotEmpty) request.fields['user_id'] = userId;
        }
      } catch (e) {
        print("Error : $e");
      }

      // Optional image
      if (_profileImageFile != null) {
        try {
          request.files.add(
            await http.MultipartFile.fromPath('image', _profileImageFile!.path),
          );
        } catch (e) {
          print("Error : $e");
        }
      }

      // Send request
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode < 200 || response.statusCode >= 300) {
        setError('Failed to update profile. (${response.statusCode})');
        setSaving(false);
        return false;
      }

      // Basic success detection
      try {
        final body = jsonDecode(response.body);
        if (body['success'] == true) {
          print("Success : $body");

          setSaving(false);
          if (context.mounted) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.home,
              (route) => false,
            );
          }
          await AppLocalStorage.setUserData(jsonEncode(body));
          AppSnackbar.showSuccess(context, message: body['msg'][0]);
          return false;
        }
      } catch (e) {
        AppSnackbar.showError(context, message: "Error : $e");
      }

      setSuccess('Profile updated successfully!');
      setSaving(false);

      // Exit edit mode
      _isEditable = false;
      notifyListeners();

      return true;
    } catch (e) {
      setError(
        'Failed to update profile. Please check your internet connection and try again.',
      );
      setSaving(false);
      return false;
    }
  }

  // Clear form
  void clearForm() {
    ownerNameController.clear();
    emailController.clear();
    phoneController.clear();
    businessNameController.clear();
    addressController.clear();
    businessLocationController.clear();
    websiteController.clear();
    descriptionController.clear();
    phoneCodeController.clear();
    _selectedBusinessTypes.clear();
    _selectedDealingWith = 'Desktops';
    _selectedCategories.clear();
    _selectedLatitude = null;
    _selectedLongitude = null;
    _selectedLocationName = '';
    _profileImagePath = null;
    _profileImageFile = null;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    ownerNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    businessNameController.dispose();
    addressController.dispose();
    businessLocationController.dispose();
    websiteController.dispose();
    descriptionController.dispose();
    phoneCodeController.dispose();
    super.dispose();
  }
}
