import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utilities/app_localstorage.dart';
import '../utilities/app_snackbar.dart';
import '../utilities/app_api_url.dart';
import '../utilities/app_constants.dart';
import '../model/app_check_api_status.dart';
import '../model/category_model.dart';
import 'otp_provider.dart';
import '../screens/otp/otp_screen.dart';

class RegisterProvider extends ChangeNotifier {
  // Form controllers
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController businessNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController businessLocationController =
      TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController alternatePhoneController =
      TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Constructor to load categories and subscriptions automatically
  RegisterProvider(BuildContext context) {
    // Load categories and subscriptions after a short delay to ensure provider is fully initialized
    Future.delayed(const Duration(milliseconds: 100), () {
      loadCategories(context);
      loadSubscriptions(context);
    });
  }

  // State variables
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String? _errorMessage;
  bool _hasAttemptedSubmission = false;
  String? _successMessage;

  // Business type and categories
  String _selectedBusinessType = 'Select your business type';
  final List<String> _selectedBusinessTypes =
      []; // Support multiple business types
  final List<String> _selectedCategories = [];

  // Phone code selection
  String _selectedPhoneCode = '+971';
  String _selectedAlternatePhoneCode = '+971';

  // Location data
  double? _selectedLatitude;
  double? _selectedLongitude;
  String _selectedLocationName = '';
  GoogleMapController? _mapController;
  LatLng? _pickedLocation;
  double? selectedLatitude;
  double? selectedLongitude;
  // Available business types
  final List<String> _businessTypes = [
    'Importer',
    'Trader',
    'Retailer',
    'Other',
  ];

  // Available categories
  List<CategoryModel> _availableCategories = [];
  final List<int> _selectedCategoryIds = []; // Store selected category IDs
  bool _isLoadingCategories = false;
  bool _hasAttemptedLoad = false; // Track if we've attempted to load categories

  // Subscription data
  List<Map<String, dynamic>> _subscriptions = [];
  bool _isLoadingSubscriptions = false;
  bool _hasAttemptedLoadSubscriptions = false;
  bool _useFreeSubscription = true;

  // Getters
  bool get isLoading => _isLoading;
  bool get isPasswordVisible => _isPasswordVisible;
  bool get isConfirmPasswordVisible => _isConfirmPasswordVisible;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get hasAttemptedSubmission => _hasAttemptedSubmission;
  String get selectedBusinessType => _selectedBusinessType;
  List<String> get selectedBusinessTypes => _selectedBusinessTypes;
  List<String> get selectedCategories => _selectedCategories;
  List<int> get selectedCategoryIds => _selectedCategoryIds;
  List<String> get businessTypes => _businessTypes;
  List<CategoryModel> get availableCategories => _availableCategories;
  bool get isLoadingCategories => _isLoadingCategories;
  bool get hasAttemptedLoad => _hasAttemptedLoad;
  List<Map<String, dynamic>> get subscriptions => _subscriptions;
  bool get isLoadingSubscriptions => _isLoadingSubscriptions;
  bool get hasAttemptedLoadSubscriptions => _hasAttemptedLoadSubscriptions;
  bool get useFreeSubscription => _useFreeSubscription;
  String get selectedPhoneCode => _selectedPhoneCode;
  String get selectedAlternatePhoneCode => _selectedAlternatePhoneCode;
  String get selectedLocationName => _selectedLocationName;
  GoogleMapController? get mapController => _mapController;
  LatLng? get pickedLocation => _pickedLocation;
  // Validation methods
  String? validateOwnerName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? validateBusinessName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Business name is required';
    }
    if (value.trim().length < 2) {
      return 'Business name must be at least 2 characters';
    }

    return null;
  }

  String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Address is required';
    }

    return null;
  }

  String? validateBusinessLocation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Business location is required';
    }
    if (value.trim().length < 3) {
      return 'Business location must be at least 3 characters';
    }

    return null;
  }

  String? validateBusinessType() {
    if (_selectedBusinessTypes.isEmpty) {
      return 'Please select at least one business type';
    }
    return null;
  }

  String? validateCategories() {
    if (_selectedCategories.isEmpty) {
      return 'Please select at least one category';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required';
    }
    // Remove any non-digit characters for validation
    String cleanPhone = value.replaceAll(RegExp(r'[^\d]'), '');

    if (cleanPhone.length < 9) {
      return 'Mobile number must be at least 10 digits';
    }
    if (cleanPhone.length > 15) {
      return 'Mobile number must be less than 15 digits';
    }
    if (!RegExp(r'^[0-9+\-\s\(\)]+$').hasMatch(value.trim())) {
      return 'Please enter a valid mobile number';
    }
    return null;
  }

  // Optional alternate phone validation (only if provided)
  String? validateAlternatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // optional - no validation required
    }
    // If user provides a value, validate it
    String cleanPhone = value.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanPhone.length < 9) {
      return 'Alternate number must be at least 10 digits';
    }
    if (cleanPhone.length > 15) {
      return 'Alternate number must be less than 15 digits';
    }
    if (!RegExp(r'^[0-9+\-\s\(\)]+$').hasMatch(value.trim())) {
      return 'Please enter a valid alternate mobile number';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (value.length > 50) {
      return 'Password must be less than 50 characters';
    }

    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // Validate all fields
  bool validateAllFields() {
    bool isValid = true;

    // Validate text fields
    if (validateOwnerName(ownerNameController.text) != null) isValid = false;
    if (validateEmail(emailController.text) != null) isValid = false;
    if (validateBusinessName(businessNameController.text) != null) {
      isValid = false;
    }
    if (validateAddress(addressController.text) != null) isValid = false;
    if (validateBusinessLocation(businessLocationController.text) != null) {
      isValid = false;
    }
    if (validatePhone(phoneController.text) != null) isValid = false;
    // Alternate phone is optional, so we don't need to check it for validation failure
    if (validateAlternatePhone(alternatePhoneController.text) != null) {
      isValid = false;
    }
    if (validatePassword(passwordController.text) != null) isValid = false;
    if (validateConfirmPassword(confirmPasswordController.text) != null) {
      isValid = false;
    }

    // Validate selections
    if (validateBusinessType() != null) isValid = false;
    if (validateCategories() != null) isValid = false;

    return isValid;
  }

  // Force validation on all fields (for form submission)
  void forceValidateAllFields() {
    // Trigger validation on all fields to show errors
    triggerValidation('ownerName');
    triggerValidation('email');
    triggerValidation('businessName');
    triggerValidation('address');
    triggerValidation('businessLocation');
    triggerValidation('phone');
    triggerValidation('alternatePhone');
    triggerValidation('password');
    triggerValidation('confirmPassword');
    triggerValidation('businessType');
    triggerValidation('categories');
  }

  // Trigger validation for specific field
  void triggerValidation(String fieldName) {
    notifyListeners();
  }

  // Get validation status for UI updates
  bool isFieldValid(String fieldName) {
    switch (fieldName) {
      case 'ownerName':
        return validateOwnerName(ownerNameController.text) == null;
      case 'email':
        return validateEmail(emailController.text) == null;
      case 'businessName':
        return validateBusinessName(businessNameController.text) == null;
      case 'address':
        return validateAddress(addressController.text) == null;
      case 'businessLocation':
        return validateBusinessLocation(businessLocationController.text) ==
            null;
      case 'phone':
        return validatePhone(phoneController.text) == null;
      case 'alternatePhone':
        return validateAlternatePhone(alternatePhoneController.text) == null;
      case 'password':
        return validatePassword(passwordController.text) == null;
      case 'confirmPassword':
        return validateConfirmPassword(confirmPasswordController.text) == null;
      case 'businessType':
        return validateBusinessType() == null;
      case 'categories':
        return validateCategories() == null;
      default:
        return true;
    }
  }

  // Get business type numeric values for multiple selection
  List<int> _getBusinessTypeValues() {
    List<int> values = [];
    for (String type in _selectedBusinessTypes) {
      switch (type.toLowerCase()) {
        case 'importer':
          values.add(1);
          break;
        case 'trader':
          values.add(2);
          break;
        case 'retailer':
          values.add(3);
          break;
      }
    }
    return values.isNotEmpty
        ? values
        : [1]; // Default to Importer if none selected
  }

  // Get business type as comma-separated string for multiple selection
  String _getBusinessTypeString() {
    List<int> values = _getBusinessTypeValues();
    return values.join(',');
  }

  // Get business type description for debugging
  String _getBusinessTypeDescription(int value) {
    switch (value) {
      case 1:
        return 'IMPORTERS';
      case 2:
        return 'TRADERS';
      case 3:
        return 'RETAILERS';
      default:
        return 'UNKNOWN';
    }
  }

  // Get business type descriptions for multiple values
  String _getBusinessTypeDescriptions(List<int> values) {
    List<String> descriptions = [];
    for (int value in values) {
      descriptions.add(_getBusinessTypeDescription(value));
    }
    return descriptions.join(', ');
  }

  // Check if field has been touched/edited
  bool isFieldTouched(String fieldName) {
    switch (fieldName) {
      case 'ownerName':
        return ownerNameController.text.isNotEmpty;
      case 'email':
        return emailController.text.isNotEmpty;
      case 'businessName':
        return businessNameController.text.isNotEmpty;
      case 'address':
        return addressController.text.isNotEmpty;
      case 'businessLocation':
        return businessLocationController.text.isNotEmpty;
      case 'phone':
        return phoneController.text.isNotEmpty;
      case 'alternatePhone':
        return alternatePhoneController.text.isNotEmpty;
      case 'password':
        return passwordController.text.isNotEmpty;
      case 'confirmPassword':
        return confirmPasswordController.text.isNotEmpty;
      case 'businessType':
        return _selectedBusinessTypes.isNotEmpty &&
            _selectedBusinessTypes.first != 'Importer';
      case 'categories':
        return _selectedCategories.isNotEmpty;
      default:
        return false;
    }
  }

  // Business type selection (single selection - for backward compatibility)
  void setBusinessType(String type) {
    _selectedBusinessType = type;
    // Also update the first item in selectedBusinessTypes
    if (_selectedBusinessTypes.isNotEmpty) {
      _selectedBusinessTypes[0] = type;
    } else {
      _selectedBusinessTypes.add(type);
    }
    notifyListeners();
  }

  // Multiple business type selection
  void toggleBusinessType(String type) {
    if (_selectedBusinessTypes.contains(type)) {
      _selectedBusinessTypes.remove(type);
      // If we removed the last one, add a default
      if (_selectedBusinessTypes.isEmpty) {
        _selectedBusinessTypes.add('Importer');
        _selectedBusinessType = 'Importer';
      } else {
        // Update the primary business type to the first selected
        _selectedBusinessType = _selectedBusinessTypes.first;
      }
    } else {
      _selectedBusinessTypes.add(type);
      // Update the primary business type to the first selected
      _selectedBusinessType = _selectedBusinessTypes.first;
    }
    triggerValidation('businessType');
    notifyListeners();
  }

  // Add business type (for multiple selection mode)
  void addBusinessType(String type) {
    if (!_selectedBusinessTypes.contains(type)) {
      _selectedBusinessTypes.add(type);
      // Update the primary business type to the first selected
      _selectedBusinessType = _selectedBusinessTypes.first;
      notifyListeners();
    }
  }

  // Remove business type (for multiple selection mode)
  void removeBusinessType(String type) {
    _selectedBusinessTypes.remove(type);
    // If we removed the last one, add a default
    if (_selectedBusinessTypes.isEmpty) {
      _selectedBusinessTypes.add('Importer');
      _selectedBusinessType = 'Importer';
    } else {
      // Update the primary business type to the first selected
      _selectedBusinessType = _selectedBusinessTypes.first;
    }
    notifyListeners();
  }

  // Check if business type is selected
  bool isBusinessTypeSelected(String type) {
    return _selectedBusinessTypes.contains(type);
  }

  // Clear all selected business types
  void clearSelectedBusinessTypes() {
    _selectedBusinessTypes.clear();
    _selectedBusinessTypes.add('Importer');
    _selectedBusinessType = 'Importer';
    notifyListeners();
  }

  // Phone code selection
  void setPhoneCode(String phoneCode) {
    _selectedPhoneCode = phoneCode;
    notifyListeners();
  }

  // Alternate phone code selection
  void setAlternatePhoneCode(String phoneCode) {
    _selectedAlternatePhoneCode = phoneCode;
    notifyListeners();
  }

  // Category selection
  void toggleCategory(CategoryModel category) {
    if (_selectedCategories.contains(category.categoryName)) {
      _selectedCategories.remove(category.categoryName);
      _selectedCategoryIds.remove(category.categoryId);
    } else {
      _selectedCategories.add(category.categoryName);
      _selectedCategoryIds.add(category.categoryId);
    }

    triggerValidation('categories');
    notifyListeners();
  }

  // Add category (for multiple selection mode)
  void addCategory(CategoryModel category) {
    if (!_selectedCategories.contains(category.categoryName)) {
      _selectedCategories.add(category.categoryName);
      _selectedCategoryIds.add(category.categoryId);
    }

    triggerValidation('categories');
    notifyListeners();
  }

  // Remove category (for multiple selection mode)
  void removeCategory(CategoryModel category) {
    _selectedCategories.remove(category.categoryName);
    _selectedCategoryIds.remove(category.categoryId);

    triggerValidation('categories');
    notifyListeners();
  }

  // Password visibility toggle
  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
    notifyListeners();
  }

  // Location selection
  void setLocation(double latitude, double longitude, String locationName) {
    _selectedLatitude = latitude;
    _selectedLongitude = longitude;
    _selectedLocationName = locationName;
    businessLocationController.text = locationName;
    notifyListeners();
  }

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
  }

  void setPickedLocation(LatLng location) {
    _pickedLocation = location;
    notifyListeners();
  }

  void onMapTap(LatLng position) async {
    _pickedLocation = position;
    selectedLatitude = position.latitude;
    selectedLongitude = position.longitude;
    _selectedLatitude = position.latitude;
    _selectedLongitude = position.longitude;

    // Reverse geocode
    try {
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
    } catch (e) {
      _selectedLocationName =
          'Lat: ${position.latitude}, Lng: ${position.longitude}';
      businessLocationController.text = _selectedLocationName;
    }

    notifyListeners();
  }

  // Use current location
  Future<void> useCurrentLocation() async {
    setLoading(true);
    clearError();

    try {
      // Check & request permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setError('Location permission denied');
          setLoading(false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setError('Location permission permanently denied');
        setLoading(false);
        return;
      }

      // Get location
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      _selectedLatitude = position.latitude;
      _selectedLongitude = position.longitude;
      _pickedLocation = LatLng(position.latitude, position.longitude);

      // Reverse geocode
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

      // Move camera to current location if controller is set
      if (_mapController != null) {
        _mapController!.animateCamera(CameraUpdate.newLatLng(_pickedLocation!));
      }

      notifyListeners();
    } catch (e) {
      setError('Failed to get current location');
      print('Location Error: $e');
    } finally {
      setLoading(false);
    }
  }

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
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

  // Register method
  Future<bool> register(BuildContext context) async {
    // Mark that submission has been attempted
    _hasAttemptedSubmission = true;

    // Force validation on all fields to show errors immediately
    forceValidateAllFields();

    // Use form validation like login screen
    if (!formKey.currentState!.validate()) {
      AppSnackbar.showError(
        context,
        message: 'Please fill all required fields correctly',
      );
      return false;
    }

    // Additional validation for dropdowns
    if (!validateAllFields()) {
      AppSnackbar.showError(
        context,
        message: 'Please fill all required fields correctly',
      );
      return false;
    }

    setLoading(true);
    clearError();

    try {
      // Prepare registration data
      final businessTypeValues = _getBusinessTypeValues();
      final businessTypeString = _getBusinessTypeString();
      print('Selected Business Types: $_selectedBusinessTypes');
      print('Business Type Values: $businessTypeValues');
      print('Business Type String: $businessTypeString');
      print(
        'Business Type Descriptions: ${_getBusinessTypeDescriptions(businessTypeValues)}',
      );

      final registrationData = {
        'owner_name': ownerNameController.text.trim(),
        'email': emailController.text.trim(),
        'business_name': businessNameController.text.trim(),
        'address': addressController.text.trim(),
        'business_location': businessLocationController.text.trim(),
        'business_type':
            businessTypeString, // Convert business type to comma-separated numeric values
        'category_ids': _selectedCategoryIds.join(
          ',',
        ), // Convert list to comma-separated string
        'mobile': _selectedPhoneCode + phoneController.text.trim(),
        'alternate_mobile':
            _selectedAlternatePhoneCode + alternatePhoneController.text.trim(),
        'device_type': AppConstants.deviceType, // Use dynamic device type
        'player_id': AppConstants.playerId.toString(), // Use actual player ID
        'password': passwordController.text.trim(),
        'phone_code': _selectedPhoneCode,
        'latitude': _selectedLatitude?.toString() ?? '0.0',
        'longitude': _selectedLongitude?.toString() ?? '0.0',
      };

      final response = await http.post(
        Uri.parse(AppApiUrl.signUp),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(registrationData),
      );
      print('registrationData: ${jsonEncode(registrationData)}');
      print('response: ${response.body}');
      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          print('responseData: $responseData');

          // Extract user ID from response
          int userId = 0;
          if (responseData['userDataArray'] != null &&
              responseData['userDataArray']['user_id'] != null) {
            userId =
                int.tryParse(
                  responseData['userDataArray']['user_id'].toString(),
                ) ??
                0;
          }

          print('Extracted user ID: $userId');

          // Call add subscription API after successful registration
          if (userId > 0) {
            if (_useFreeSubscription == true &&
                _subscriptions.isNotEmpty &&
                _subscriptions[0]['type']?.toString().toLowerCase() == "Free") {
              print('Calling add subscription API with user ID: $userId');

              final subscriptionSuccess = await addSubscription(
                context,
                userId,
                _subscriptions[0],
              );

              if (!subscriptionSuccess) {
                print(
                  'Add subscription failed, but registration was successful',
                );
                // Don't fail the registration process, just log the error
              } else {
                print('Add subscription successful');
              }
            }
          } else {
            print('Could not extract user ID, skipping add subscription API');
          }

          // Store user data if needed
          await AppLocalStorage.setUserData(jsonEncode(responseData));
          print('responseData: ${AppLocalStorage.getUserData()}');

          AppSnackbar.showSuccess(
            context,
            message: 'Account created successfully! Please verify your email.',
          );

          setLoading(false);

          if (context.mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ChangeNotifierProvider(
                  create: (context) =>
                      OtpProvider()
                        ..setEmailAndType(emailController.text.trim(), 'email'),
                  child: const OtpScreen(email: '', otpType: 'email'),
                ),
              ),
            );
          }
          return true;
        } else {
          print('responseData: ${responseData['msg'][0]}');
          AppSnackbar.showError(
            context,
            title: 'Registration Failed',
            message:
                responseData['msg'][0] ??
                'Registration failed. Please try again.',
          );
          setLoading(false);
          return false;
        }
      } else {
        print('responseData: ${response.body}');
        AppSnackbar.showError(
          context,
          title: 'Registration Failed',
          message: 'Server error. Please try again later.',
        );
        setLoading(false);
        return false;
      }
    } catch (e) {
      print('responseData: $e');
      AppSnackbar.showError(
        context,
        title: 'Registration Failed',
        message: 'Network error. Please check your connection and try again.',
      );
      setLoading(false);
      return false;
    }
  }

  // Load categories from API
  Future<void> loadCategories(BuildContext context) async {
    _hasAttemptedLoad = true;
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
          _availableCategories = categoryResponse.categories;
        }
      }
    } catch (e) {
      print('loadCategories error: $e');
      AppSnackbar.showError(
        context,
        message: 'Network error. Please check your connection and try again.',
      );
      // Handle error silently
    } finally {
      _isLoadingCategories = false;
      notifyListeners();
    }
  }

  // Load subscriptions from API
  Future<void> loadSubscriptions(BuildContext context) async {
    _hasAttemptedLoadSubscriptions = true;
    _isLoadingSubscriptions = true;
    notifyListeners();

    try {
      print('Calling getSubscription API: ${AppApiUrl.getSubscription}');
      final response = await http.get(
        Uri.parse(AppApiUrl.getSubscription),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('getSubscription API response status: ${response.statusCode}');
      print('getSubscription API response body: ${response.body}');

      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);
        print('getSubscription response: $responseData');

        if (responseData['success'] == true) {
          // Check if subscription_arr exists and is a list
          if (responseData['subscription_arr'] != null &&
              responseData['subscription_arr'] is List) {
            // Filter subscriptions with type = 'Free'
            _subscriptions = List<Map<String, dynamic>>.from(
              (responseData['subscription_arr'] as List)
                  .where(
                    (sub) => sub['type']?.toString().toLowerCase() == 'free',
                  )
                  .map((sub) => Map<String, dynamic>.from(sub)),
            );
          } else {
            // If subscription_arr is not valid, store the whole response
            _subscriptions = [responseData];
          }

          print(
            'Successfully loaded ${_subscriptions.length} Free subscriptions',
          );
          print("Free Subscription Data Stored : $_subscriptions");
        } else {
          print(
            'getSubscription failed: ${responseData['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        print('getSubscription API error: ${response.statusCode}');
      }
    } catch (e) {
      print('loadSubscriptions error: $e');
      AppSnackbar.showError(
        context,
        message: 'Failed to load subscriptions. Please try again.',
      );
    } finally {
      _isLoadingSubscriptions = false;
      notifyListeners();
    }
  }

  // Refresh subscriptions manually
  Future<void> refreshSubscriptions(BuildContext context) async {
    _hasAttemptedLoadSubscriptions = false;
    await loadSubscriptions(context);
  }

  // Toggle free subscription selection
  void toggleFreeSubscription(bool value) {
    _useFreeSubscription = value;
    print("Yes $_useFreeSubscription");
    notifyListeners();
  }

  // Get free subscription (if available)
  Map<String, dynamic>? get freeSubscription {
    try {
      return _subscriptions.firstWhere(
        (sub) =>
            sub['price'] == 0 ||
            sub['is_free'] == true ||
            sub['type']?.toString().toLowerCase().contains('free') == true,
      );
    } catch (e) {
      return null;
    }
  }

  // Add subscription API
  Future<bool> addSubscription(
    BuildContext context,
    int userId,
    subscriptionDetails,
  ) async {
    try {
      print('Calling add subscription API: ${AppApiUrl.addSubscription}');

      // Prepare subscription data
      final subscriptionData = {
        'user_id': userId,
        'plan_name': subscriptionDetails['plan_name'],
        'type': subscriptionDetails['type'],
        'days': subscriptionDetails['days'], // Free: 30 days, Paid: 365 days
        'amount': subscriptionDetails['amount'], // Free: 0, Paid: 89
        'payment_status': 1, // Free: completed, Paid: pending
        'payment_type': 2, // Free: cash, Paid: online
        'product_limit':
            subscriptionDetails['product_limit']?.toString() ?? '0',
        'unlimited_products':
            subscriptionDetails['unlimited_products']?.toString() ?? '0',
        'image_limit': subscriptionDetails['image_limit']?.toString() ?? '0',
        'unlimited_images':
            subscriptionDetails['unlimited_images']?.toString() ?? '0',
        'search_limit': subscriptionDetails['search_limit']?.toString() ?? '0',
        'unlimited_search_limit':
            subscriptionDetails['unlimited_search_limit']?.toString() ?? '0',
      };

      print('Add subscription data: ${jsonEncode(subscriptionData)}');

      final response = await http.post(
        Uri.parse(AppApiUrl.addSubscription),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(subscriptionData),
      );

      print('Add subscription API response status: ${response.statusCode}');
      print('Add subscription API response body: ${response.body}');

      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);
        print('Add subscription parsed response: $responseData');

        if (responseData['success'] == true) {
          print('Add subscription successful');
          return true;
        } else {
          print(
            'Add subscription failed: ${responseData['message'] ?? 'Unknown error'}',
          );
          AppSnackbar.showError(
            context,
            title: 'Subscription Failed',
            message:
                responseData['message'] ??
                'Failed to add subscription. Please try again.',
          );
          return false;
        }
      } else {
        print('Add subscription API error: ${response.statusCode}');
        AppSnackbar.showError(
          context,
          title: 'Subscription Failed',
          message: 'Server error. Please try again later.',
        );
        return false;
      }
    } catch (e) {
      print('Add subscription error: $e');
      AppSnackbar.showError(
        context,
        title: 'Subscription Failed',
        message: 'Network error. Please check your connection and try again.',
      );
      return false;
    }
  }

  // Clear form
  void clearForm() {
    ownerNameController.clear();
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    businessNameController.clear();
    addressController.clear();
    businessLocationController.clear();
    phoneController.clear();
    alternatePhoneController.clear();
    _selectedBusinessType = 'Importer';
    _selectedBusinessTypes.clear();
    _selectedBusinessTypes.add('Importer');
    _selectedCategories.clear();
    _selectedCategoryIds.clear();
    _selectedPhoneCode = '+971';
    _selectedAlternatePhoneCode = '+971';
    _selectedLatitude = null;
    _selectedLongitude = null;
    _selectedLocationName = '';
    _isPasswordVisible = false;
    _isConfirmPasswordVisible = false;
    _errorMessage = null;
    _successMessage = null;
    _hasAttemptedLoad = false;
    _hasAttemptedLoadSubscriptions = false;
    _subscriptions.clear();
    _useFreeSubscription = false;
    notifyListeners();
  }

  @override
  void dispose() {
    ownerNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    businessNameController.dispose();
    addressController.dispose();
    businessLocationController.dispose();
    phoneController.dispose();
    alternatePhoneController.dispose();
    super.dispose();
  }
}
