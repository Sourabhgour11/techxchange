import 'package:TechXChange/app/utilities/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../providers/register_provider.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_Images.dart';
import '../../utilities/app_routes.dart';
import '../../utilities/app_languages.dart';
import '../../utilities/app_button.dart';
import '../../model/category_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _requestedInitialLocation = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();

    // Categories will be loaded automatically by the RegisterProvider constructor
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );
  }

  void _startAnimations() {
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Country codes data
  List<Map<String, String>> _getCountryCodes() {
    return [
      {'name': 'United Arab Emirates', 'code': '+971', 'flag': '🇦🇪'},
      {'name': 'United States', 'code': '+1', 'flag': '🇺🇸'},
      {'name': 'United Kingdom', 'code': '+44', 'flag': '🇬🇧'},
      {'name': 'India', 'code': '+91', 'flag': '🇮🇳'},
      {'name': 'Brazil', 'code': '+55', 'flag': '🇧🇷'},
      {'name': 'Turkey', 'code': '+90', 'flag': '🇹🇷'},
      {'name': 'Israel', 'code': '+972', 'flag': '🇮🇱'},
      {'name': 'Saudi Arabia', 'code': '+966', 'flag': '🇸🇦'},
    ];
  }

  void _showCategoryDropdown(
    BuildContext context,
    RegisterProvider registerProvider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChangeNotifierProvider.value(
        value: registerProvider,
        child: Consumer<RegisterProvider>(
          builder: (context, provider, child) => Container(
            height: MediaQuery.of(context).size.height * 0.6,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select your categories',
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF212121),
                        ),
                      ),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Done',
                              style: TextStyle(
                                fontFamily: AppFonts.fontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1E88E5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const Divider(),

                // Categories list
                Expanded(
                  child: Builder(
                    builder: (context) {
                      // Fallback: If categories are not loaded and not loading, and we haven't attempted to load yet, try to load them
                      if (!provider.isLoadingCategories &&
                          provider.availableCategories.isEmpty &&
                          !provider.hasAttemptedLoad) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          provider.loadCategories(context);
                        });
                      }

                      if (provider.isLoadingCategories) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                color: const Color(0xFF1E88E5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Loading categories...',
                                style: TextStyle(
                                  fontFamily: AppFonts.fontFamily,
                                  fontSize: 16,
                                  color: const Color(0xFF616161),
                                ),
                              ),
                            ],
                          ),
                        );
                      } else if (provider.availableCategories.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.category_outlined,
                                size: 48,
                                color: const Color(0xFF9E9E9E),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No categories available',
                                style: TextStyle(
                                  fontFamily: AppFonts.fontFamily,
                                  fontSize: 16,
                                  color: const Color(0xFF616161),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        );
                      } else {
                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: provider.availableCategories.length,
                          itemBuilder: (context, index) {
                            final category =
                                provider.availableCategories[index];
                            final isSelected = provider.selectedCategories
                                .contains(category.categoryName);

                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Checkbox(
                                value: isSelected,
                                onChanged: (bool? value) {
                                  if (value == true) {
                                    provider.addCategory(category);
                                  } else {
                                    provider.removeCategory(category);
                                  }
                                },
                                activeColor: const Color(0xFF1E88E5),
                              ),
                              title: Text(
                                category.categoryName,
                                style: TextStyle(
                                  fontFamily: AppFonts.fontFamily,
                                  fontSize: 16,
                                  color: const Color(0xFF212121),
                                ),
                              ),
                            );
                          },
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCountryCodeDropdown(
    BuildContext context,
    RegisterProvider registerProvider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChangeNotifierProvider.value(
        value: registerProvider,
        child: Consumer<RegisterProvider>(
          builder: (context, provider, child) => Container(
            height: MediaQuery.of(context).size.height * 0.5,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Country Code',
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF212121),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Done',
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1E88E5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(),

                // Country codes list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _getCountryCodes().length,
                    itemBuilder: (context, index) {
                      final countryCode = _getCountryCodes()[index];
                      final isSelected =
                          provider.selectedPhoneCode == countryCode['code']!;

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Text(
                          countryCode['flag']!,
                          style: const TextStyle(fontSize: 24),
                        ),
                        title: Text(
                          countryCode['name']!,
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 16,
                            color: const Color(0xFF212121),
                          ),
                        ),
                        trailing: Text(
                          countryCode['code']!,
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFF1E88E5)
                                : const Color(0xFF616161),
                          ),
                        ),
                        onTap: () {
                          provider.setPhoneCode(countryCode['code']!);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAlternateCountryCodeDropdown(
    BuildContext context,
    RegisterProvider registerProvider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChangeNotifierProvider.value(
        value: registerProvider,
        child: Consumer<RegisterProvider>(
          builder: (context, provider, child) => Container(
            height: MediaQuery.of(context).size.height * 0.5,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select  Country Code',
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF212121),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Done',
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1E88E5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _getCountryCodes().length,
                    itemBuilder: (context, index) {
                      final countryCode = _getCountryCodes()[index];
                      final isSelected =
                          provider.selectedAlternatePhoneCode ==
                          countryCode['code']!;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Text(
                          countryCode['flag']!,
                          style: const TextStyle(fontSize: 24),
                        ),
                        title: Text(
                          countryCode['name']!,
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 16,
                            color: const Color(0xFF212121),
                          ),
                        ),
                        trailing: Text(
                          countryCode['code']!,
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFF1E88E5)
                                : const Color(0xFF616161),
                          ),
                        ),
                        onTap: () {
                          provider.setAlternatePhoneCode(countryCode['code']!);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBusinessTypeDropdown(
    BuildContext context,
    RegisterProvider registerProvider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChangeNotifierProvider.value(
        value: registerProvider,
        child: Consumer<RegisterProvider>(
          builder: (context, provider, child) => Container(
            height: MediaQuery.of(context).size.height * 0.4,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Business Types',
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF212121),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Done',
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1E88E5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(),

                // Business Types list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: provider.businessTypes.length,
                    itemBuilder: (context, index) {
                      final businessType = provider.businessTypes[index];
                      final isSelected = provider.isBusinessTypeSelected(
                        businessType,
                      );

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Checkbox(
                          value: isSelected,
                          onChanged: (bool? value) {
                            provider.toggleBusinessType(businessType);
                          },
                          activeColor: const Color(0xFF1E88E5),
                        ),
                        title: Text(
                          businessType,
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 16,
                            color: const Color(0xFF212121),
                          ),
                        ),
                        onTap: () {
                          provider.toggleBusinessType(businessType);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => RegisterProvider(context),
      child: Scaffold(
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(gradient: AppConstants.gradientColors),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width > 600 ? 24 : 16,
                ),
                child: AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          children: [
                            const SizedBox(height: 20),

                            // Header section
                            _buildHeader(),

                            const SizedBox(height: 30),

                            // Registration form
                            _buildRegisterForm(),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Logo
        Container(
          width: MediaQuery.of(context).size.width > 600 ? 140 : 120,
          height: MediaQuery.of(context).size.width > 600 ? 140 : 120,
          decoration: BoxDecoration(
            shape: BoxShape.rectangle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E88E5).withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRect(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                shape: BoxShape.rectangle,
                color: AppColors.whiteColor,
              ),
              child: Center(
                child: Image.asset(
                  AppImages.logo,
                  width: MediaQuery.of(context).size.width > 600 ? 140 : 120,
                  height: MediaQuery.of(context).size.width > 600 ? 140 : 120,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Title
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          child: Text(
            AppLanguages.createAnAccount,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: MediaQuery.of(context).size.width > 600 ? 32 : 28,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF212121),
              letterSpacing: 0.5,
            ),
          ),
        ),

        const SizedBox(height: 8),

        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          child: Text(
            AppLanguages.joinTechXchangeAndStartYourBusinessJourney,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: MediaQuery.of(context).size.width > 600 ? 18 : 16,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF616161),
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Consumer<RegisterProvider>(
      builder: (context, registerProvider, child) {
        if (!_requestedInitialLocation &&
            registerProvider.selectedLatitude == null &&
            registerProvider.selectedLongitude == null &&
            !registerProvider.isLoading) {
          _requestedInitialLocation = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            registerProvider.useCurrentLocation();
          });
        }
        // Fallback: If categories are not loaded and not loading, and we haven't attempted to load yet, try to load them
        if (!registerProvider.isLoadingCategories &&
            registerProvider.availableCategories.isEmpty &&
            !registerProvider.hasAttemptedLoad) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            registerProvider.loadCategories(context);
          });
        }

        // Debug: Print subscription data when available
        if (registerProvider.subscriptions.isNotEmpty) {
          print(
            'Registration Screen - Available subscriptions: ${registerProvider.subscriptions.length}',
          );
          for (int i = 0; i < registerProvider.subscriptions.length; i++) {
            print('Subscription $i: ${registerProvider.subscriptions[i]}');
          }
        }

        return Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width > 600
                ? 600
                : MediaQuery.of(context).size.width * 0.95,
          ),
          padding: EdgeInsets.all(
            MediaQuery.of(context).size.width > 600 ? 24 : 16,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                spreadRadius: 0,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Form(
            key: registerProvider.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Owner's Name
                _buildOwnerNameField(registerProvider),

                const SizedBox(height: 20),
                // Business Name
                _buildBusinessNameField(registerProvider),

                const SizedBox(height: 20),

                // Email
                _buildEmailField(registerProvider),

                const SizedBox(height: 20),
                _buildPhoneField(registerProvider),

                const SizedBox(height: 20),

                // Alternate Mobile Number
                _buildAlternatePhoneField(registerProvider),

                const SizedBox(height: 20),

                // Business Type
                _buildBusinessTypeField(registerProvider),

                const SizedBox(height: 20),

                // Categories
                _buildCategoriesField(registerProvider),

                const SizedBox(height: 20),

                // Address
                _buildAddressField(registerProvider),

                const SizedBox(height: 20),

                // Business Location with Map
                _buildBusinessLocationSection(registerProvider),

                const SizedBox(height: 20),

                // Password
                _buildPasswordField(registerProvider),

                const SizedBox(height: 20),

                // Confirm Password
                _buildConfirmPasswordField(registerProvider),

                const SizedBox(height: 20),

                // Subscription Selection
                _buildSubscriptionSelectionField(registerProvider),

                const SizedBox(height: 20),

                // Error/Success messages
                if (registerProvider.errorMessage != null)
                  _buildErrorMessage(registerProvider.errorMessage!),

                if (registerProvider.successMessage != null)
                  _buildSuccessMessage(registerProvider.successMessage!),

                const SizedBox(height: 16),

                // Register button
                _buildRegisterButton(registerProvider),

                const SizedBox(height: 20),

                // Login link
                _buildLoginLink(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOwnerNameField(RegisterProvider registerProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.name,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: registerProvider.ownerNameController,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            registerProvider.clearError();
            registerProvider.triggerValidation('ownerName');
          },
          decoration: _getInputDecoration(
            hintText: AppLanguages.enterName,
            prefixIcon: Icons.person_outline,
            isValid: registerProvider.isFieldValid('ownerName'),
            isTouched: registerProvider.isFieldTouched('ownerName'),
            hasAttemptedSubmission: registerProvider.hasAttemptedSubmission,
          ),
          validator: registerProvider.validateOwnerName,
        ),
      ],
    );
  }

  Widget _buildEmailField(RegisterProvider registerProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.emailId,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: registerProvider.emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            registerProvider.clearError();
            registerProvider.triggerValidation('email');
          },
          decoration: _getInputDecoration(
            hintText: AppLanguages.enterYourEmailAddress,
            prefixIcon: Icons.email_outlined,
            isValid: registerProvider.isFieldValid('email'),
            isTouched: registerProvider.isFieldTouched('email'),
            hasAttemptedSubmission: registerProvider.hasAttemptedSubmission,
          ),
          validator: registerProvider.validateEmail,
        ),
      ],
    );
  }

  Widget _buildPasswordField(RegisterProvider registerProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.createPassword,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: registerProvider.passwordController,
          obscureText: !registerProvider.isPasswordVisible,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            registerProvider.clearError();
            registerProvider.triggerValidation('password');
            registerProvider.triggerValidation('confirmPassword');
          },
          decoration: _getPasswordInputDecoration(
            hintText: AppLanguages.enterYourPassword,
            prefixIcon: Icons.lock_outlined,
            isPasswordVisible: registerProvider.isPasswordVisible,
            onToggleVisibility: registerProvider.togglePasswordVisibility,
            isValid: registerProvider.isFieldValid('password'),
            isTouched: registerProvider.isFieldTouched('password'),
            hasAttemptedSubmission: registerProvider.hasAttemptedSubmission,
          ),
          validator: registerProvider.validatePassword,
        ),
      ],
    );
  }

  Widget _buildConfirmPasswordField(RegisterProvider registerProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.confirmPassword,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: registerProvider.confirmPasswordController,
          obscureText: !registerProvider.isConfirmPasswordVisible,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            registerProvider.clearError();
            registerProvider.triggerValidation('confirmPassword');
          },
          decoration: _getPasswordInputDecoration(
            hintText: AppLanguages.confirmYourPassword,
            prefixIcon: Icons.lock_outlined,
            isPasswordVisible: registerProvider.isConfirmPasswordVisible,
            onToggleVisibility:
                registerProvider.toggleConfirmPasswordVisibility,
            isValid: registerProvider.isFieldValid('confirmPassword'),
            isTouched: registerProvider.isFieldTouched('confirmPassword'),
            hasAttemptedSubmission: registerProvider.hasAttemptedSubmission,
          ),
          validator: registerProvider.validateConfirmPassword,
        ),
      ],
    );
  }

  Widget _buildBusinessNameField(RegisterProvider registerProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.businessName,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: registerProvider.businessNameController,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            registerProvider.clearError();
            registerProvider.triggerValidation('businessName');
          },
          decoration: _getInputDecoration(
            hintText: AppLanguages.enterYourBusinessName,
            prefixIcon: Icons.business_outlined,
            isValid: registerProvider.isFieldValid('businessName'),
            isTouched: registerProvider.isFieldTouched('businessName'),
            hasAttemptedSubmission: registerProvider.hasAttemptedSubmission,
          ),
          validator: registerProvider.validateBusinessName,
        ),
      ],
    );
  }

  Widget _buildAddressField(RegisterProvider registerProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.address,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: registerProvider.addressController,
          textInputAction: TextInputAction.next,
          maxLines: 2,
          onChanged: (value) {
            registerProvider.clearError();
            registerProvider.triggerValidation('address');
          },
          decoration: _getInputDecoration(
            hintText: AppLanguages.enterYourCompleteAddress,
            prefixIcon: Icons.location_on_outlined,
            isValid: registerProvider.isFieldValid('address'),
            isTouched: registerProvider.isFieldTouched('address'),
            hasAttemptedSubmission: registerProvider.hasAttemptedSubmission,
          ),
          validator: registerProvider.validateAddress,
        ),
      ],
    );
  }

  Widget _buildBusinessLocationSection(RegisterProvider registerProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.businessLocation,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),

        SizedBox(
          height: 250, // or use MediaQuery for responsive height
          width: double.infinity,
          child: GoogleMap(
            initialCameraPosition: CameraPosition(
              target:
                  registerProvider.pickedLocation ??
                  LatLng(
                    registerProvider.selectedLatitude ?? 0.0,
                    registerProvider.selectedLongitude ?? 0.0,
                  ),
              zoom: 14,
            ),
            onMapCreated: (controller) {
              registerProvider.setMapController(controller);
              final double? lat = registerProvider.selectedLatitude;
              final double? lng = registerProvider.selectedLongitude;
              if (lat != null && lng != null) {
                controller.moveCamera(
                  CameraUpdate.newLatLngZoom(LatLng(lat, lng), 14),
                );
              }
            },
            onTap: registerProvider.onMapTap,
            markers: registerProvider.pickedLocation == null
                ? {}
                : {
                    Marker(
                      markerId: const MarkerId("picked-location"),
                      position: registerProvider.pickedLocation!,
                    ),
                  },
            myLocationEnabled: true, // shows blue dot
            myLocationButtonEnabled: false, // you already have a button
          ),
        ),

        const SizedBox(height: 12),

        // Use Current Location button
        SizedBox(
          width: double.infinity,
          child: AppButtonOutline(
            text: AppLanguages.useCurrentLocation,
            onPressed: registerProvider.isLoading
                ? null
                : () => registerProvider.useCurrentLocation(),
            isLoading: registerProvider.isLoading,
            size: AppButtonSize.medium,
            icon: Icons.my_location,
          ),
        ),

        const SizedBox(height: 12),

        // Business Location text field
        TextFormField(
          controller: registerProvider.businessLocationController,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            registerProvider.clearError();
            registerProvider.triggerValidation('businessLocation');
          },
          decoration: _getInputDecoration(
            hintText: AppLanguages.businessLocation,
            prefixIcon: Icons.location_city_outlined,
            isValid: registerProvider.isFieldValid('businessLocation'),
            isTouched: registerProvider.isFieldTouched('businessLocation'),
            hasAttemptedSubmission: registerProvider.hasAttemptedSubmission,
          ),
          validator: registerProvider.validateBusinessLocation,
        ),
      ],
    );
  }

  Widget _buildBusinessTypeField(RegisterProvider registerProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.businessType,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),

        // Business Type Dropdown
        GestureDetector(
          onTap: () {
            _showBusinessTypeDropdown(context, registerProvider);
            registerProvider.triggerValidation('businessType');
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color:
                  !registerProvider.isFieldTouched('businessType') &&
                      !registerProvider.hasAttemptedSubmission
                  ? const Color(0xFFF5F5F5)
                  : registerProvider.isFieldValid('businessType')
                  ? const Color(0xFF4CAF50).withOpacity(0.05)
                  : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    !registerProvider.isFieldTouched('businessType') &&
                        !registerProvider.hasAttemptedSubmission
                    ? const Color(0xFFE0E0E0)
                    : registerProvider.isFieldValid('businessType')
                    ? const Color(0xFF4CAF50)
                    : registerProvider.validateBusinessType() != null
                    ? const Color(0xFFF44336)
                    : const Color(0xFFE0E0E0),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    registerProvider.selectedBusinessTypes.length > 1
                        ? '${registerProvider.selectedBusinessTypes.length} selected'
                        : registerProvider.selectedBusinessType,
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 16,
                      color:
                          !registerProvider.isFieldTouched('businessType') &&
                              !registerProvider.hasAttemptedSubmission
                          ? const Color(0xFF9E9E9E)
                          : const Color(0xFF212121),
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (registerProvider.isFieldValid('businessType'))
                      Icon(
                        Icons.check_circle,
                        color: const Color(0xFF4CAF50),
                        size: 20,
                      ),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color:
                          !registerProvider.isFieldTouched('businessType') &&
                              !registerProvider.hasAttemptedSubmission
                          ? const Color(0xFF9E9E9E)
                          : registerProvider.isFieldValid('businessType')
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFF1E88E5),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Validation error for business type
        if (registerProvider.validateBusinessType() != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              registerProvider.validateBusinessType()!,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 12,
                color: const Color(0xFFF44336),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCategoriesField(RegisterProvider registerProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.dealingWith,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),

        const SizedBox(height: 12),

        // Categories Dropdown
        GestureDetector(
          onTap: () {
            _showCategoryDropdown(context, registerProvider);
            registerProvider.triggerValidation('categories');
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color:
                  !registerProvider.isFieldTouched('categories') &&
                      !registerProvider.hasAttemptedSubmission
                  ? const Color(0xFFF5F5F5)
                  : registerProvider.isFieldValid('categories')
                  ? const Color(0xFF4CAF50).withOpacity(0.05)
                  : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    !registerProvider.isFieldTouched('categories') &&
                        !registerProvider.hasAttemptedSubmission
                    ? const Color(0xFFE0E0E0)
                    : registerProvider.isFieldValid('categories')
                    ? const Color(0xFF4CAF50)
                    : registerProvider.validateCategories() != null
                    ? const Color(0xFFF44336)
                    : const Color(0xFFE0E0E0),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Selected categories display
                if (registerProvider.selectedCategories.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: registerProvider.selectedCategories.map((
                      categoryName,
                    ) {
                      // Find the corresponding CategoryModel
                      final category = registerProvider.availableCategories
                          .firstWhere(
                            (cat) => cat.categoryName == categoryName,
                            orElse: () => CategoryModel(
                              categoryId: 0,
                              categoryName: categoryName,
                              image: '',
                              createTime: '',
                            ),
                          );

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E88E5).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF1E88E5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              categoryName,
                              style: TextStyle(
                                fontFamily: AppFonts.fontFamily,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF1E88E5),
                              ),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () =>
                                  registerProvider.removeCategory(category),
                              child: Icon(
                                Icons.close,
                                size: 14,
                                color: const Color(0xFF1E88E5),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),

                // Hint text
                if (registerProvider.selectedCategories.isEmpty)
                  Text(
                    'Select your categories',
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 16,
                      color:
                          !registerProvider.isFieldTouched('categories') &&
                              !registerProvider.hasAttemptedSubmission
                          ? const Color(0xFF9E9E9E)
                          : const Color(0xFF9E9E9E),
                    ),
                  ),

                // Dropdown arrow
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (registerProvider.isFieldValid('categories'))
                        Icon(
                          Icons.check_circle,
                          color: const Color(0xFF4CAF50),
                          size: 20,
                        ),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color:
                            !registerProvider.isFieldTouched('categories') &&
                                !registerProvider.hasAttemptedSubmission
                            ? const Color(0xFF9E9E9E)
                            : registerProvider.isFieldValid('categories')
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFF1E88E5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Validation error for categories
        if (registerProvider.validateCategories() != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              registerProvider.validateCategories()!,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 12,
                color: const Color(0xFFF44336),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPhoneField(RegisterProvider registerProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.mobileNumber,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),

        // Merged country code + phone number field
        TextFormField(
          controller: registerProvider.phoneController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            registerProvider.clearError();
            registerProvider.triggerValidation('phone');
          },
          decoration:
              _getPhoneInputDecoration(
                hintText: AppLanguages.enterYourMobileNumber,
                isValid: registerProvider.isFieldValid('phone'),
                isTouched: registerProvider.isFieldTouched('phone'),
                hasAttemptedSubmission: registerProvider.hasAttemptedSubmission,
              ).copyWith(
                prefixIconConstraints: const BoxConstraints(minWidth: 0),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 2, right: 4),
                  child: GestureDetector(
                    onTap: () =>
                        _showCountryCodeDropdown(context, registerProvider),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.flag,
                            size: 16,
                            color: Color(0xFF1E88E5),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            registerProvider.selectedPhoneCode,
                            style: TextStyle(
                              fontFamily: AppFonts.fontFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF212121),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            size: 18,
                            color: Color(0xFF1E88E5),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 1,
                            height: 18,
                            color: const Color(0xFFE0E0E0),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          validator: registerProvider.validatePhone,
        ),
      ],
    );
  }

  Widget _buildAlternatePhoneField(RegisterProvider registerProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLanguages.alternateMobileNumber,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: registerProvider.alternatePhoneController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            registerProvider.clearError();
            registerProvider.triggerValidation('alternatePhone');
          },
          decoration:
              _getPhoneInputDecoration(
                hintText: AppLanguages.enterYourAlternateMobileNumber,
                isValid: registerProvider.isFieldValid('alternatePhone'),
                isTouched: registerProvider.isFieldTouched('alternatePhone'),
                hasAttemptedSubmission: registerProvider.hasAttemptedSubmission,
              ).copyWith(
                prefixIconConstraints: const BoxConstraints(minWidth: 0),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 2, right: 4),
                  child: GestureDetector(
                    onTap: () => _showAlternateCountryCodeDropdown(
                      context,
                      registerProvider,
                    ),

                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.flag,
                            size: 16,
                            color: Color(0xFF1E88E5),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            registerProvider.selectedAlternatePhoneCode,
                            style: TextStyle(
                              fontFamily: AppFonts.fontFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF212121),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            size: 18,
                            color: Color(0xFF1E88E5),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 1,
                            height: 18,
                            color: const Color(0xFFE0E0E0),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          validator: registerProvider.validateAlternatePhone,
        ),
      ],
    );
  }

  Widget _buildErrorMessage(String errorMessage) {
    return Container(
      width: MediaQuery.of(context).size.width * 100 / 90,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.redColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF44336).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AppColors.redColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              errorMessage,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.redColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessMessage(String successMessage) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.greenColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.greenColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            color: AppColors.greenColor,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              successMessage,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.greenColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterButton(RegisterProvider registerProvider) {
    return AppButton(
      text: AppLanguages.createAccount,
      onPressed: registerProvider.isLoading
          ? null
          : () => registerProvider.register(context),
      isLoading: registerProvider.isLoading,
      isFullWidth: true,
      size: AppButtonSize.large,
      icon: Icons.person_add,
    );
  }

  Widget _buildLoginLink() {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.9,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              AppLanguages.alreadyHaveAnAccount,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondaryColor,
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () {
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            },
            child: Text(
              AppLanguages.login,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionSelectionField(RegisterProvider registerProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Use Free Subscription',
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 12),

        // Yes/No Radio buttons
        Row(
          children: [
            Expanded(
              child: RadioListTile<bool>(
                value: true,
                groupValue: registerProvider.useFreeSubscription,
                onChanged: (value) {
                  if (value != null) {
                    registerProvider.toggleFreeSubscription(value);
                  }
                },
                title: Text(
                  'Yes',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondaryColor,
                  ),
                ),
                activeColor: AppColors.primaryColor,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            // Expanded(
            //   child: RadioListTile<bool>(
            //     value: false,
            //     groupValue: registerProvider.useFreeSubscription,
            //     onChanged: (value) {
            //       if (value != null) {
            //         registerProvider.toggleFreeSubscription(value);
            //       }
            //     },
            //     title: Text(
            //       'No',
            //       style: TextStyle(
            //         fontFamily: AppFonts.fontFamily,
            //         fontSize: 16,
            //         fontWeight: FontWeight.w500,
            //         color: AppColors.textSecondaryColor,
            //       ),
            //     ),
            //     activeColor: AppColors.primaryColor,
            //     contentPadding: EdgeInsets.zero,
            //   ),
            // ),
          ],
        ),

        // Show free subscription description if Yes is selected
        if (registerProvider.useFreeSubscription)
          _buildFreeSubscriptionDescription(registerProvider),
      ],
    );
  }

  Widget _buildFreeSubscriptionDescription(RegisterProvider registerProvider) {
    // Get the free subscription data from API
    final freeSubscription = registerProvider.freeSubscription;

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.9,
      ),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.greenColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  freeSubscription?['plan_name'] ?? 'Free Subscription Details',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondaryColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            'With our free subscription plan, you get:',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondaryColor,
            ),
          ),
          const SizedBox(height: 8),

          // Features list from API data
          if (_getSubscriptionFeatures(freeSubscription).isNotEmpty) ...[
            ..._getSubscriptionFeatures(freeSubscription).map((feature) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: const Color(0xFF4CAF50),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        feature,
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 13,
                          color: const Color(0xFF616161),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ] else if (freeSubscription != null) ...[
            // Show basic subscription info if no specific features
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: const Color(0xFF4CAF50),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Subscription plan activated',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 13,
                        color: const Color(0xFF616161),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Subscription details
          if (freeSubscription != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF4CAF50).withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        color: const Color(0xFF4CAF50),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Duration: ${freeSubscription['days'] ?? '30'} days',
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF4CAF50),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.attach_money,
                        color: const Color(0xFF4CAF50),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Amount: \$${freeSubscription['amount'] ?? '0.00'}',
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF4CAF50),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF4CAF50).withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.star, color: const Color(0xFF4CAF50), size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Perfect for getting started with your business journey!',
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF4CAF50),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getSubscriptionFeatures(Map<String, dynamic>? subscription) {
    if (subscription == null) {
      return [];
    }

    List<String> features = [];

    // Add product-related features from API
    if (subscription['unlimited_products'] != null &&
        subscription['unlimited_products'].toString().isNotEmpty) {
      features.add(subscription['unlimited_products']);
    } else if (subscription['product_limit'] != null &&
        subscription['product_limit'].toString().isNotEmpty) {
      features.add(
        'Product uploads (up to ${subscription['product_limit']} products)',
      );
    }

    // Add search-related features from API
    if (subscription['unlimited_search_limit'] != null &&
        subscription['unlimited_search_limit'].toString().isNotEmpty) {
      features.add(subscription['unlimited_search_limit']);
    } else if (subscription['search_limit'] != null &&
        subscription['search_limit'].toString().isNotEmpty) {
      features.add('Search access (${subscription['search_limit']} searches)');
    }

    // Add image-related features from API
    if (subscription['image_limit'] != null &&
        subscription['image_limit'].toString().isNotEmpty) {
      features.add(
        'Image uploads (up to ${subscription['image_limit']} per product)',
      );
    }

    // Add plan type information from API
    if (subscription['type_label'] != null &&
        subscription['type_label'].toString().isNotEmpty) {
      features.add('${subscription['type_label']} plan access');
    }

    // Add user type information from API
    if (subscription['user_types_label'] != null &&
        subscription['user_types_label'].toString().isNotEmpty) {
      features.add('Access for ${subscription['user_types_label']} users');
    }

    // Add duration information from API
    if (subscription['days'] != null &&
        subscription['days'].toString().isNotEmpty) {
      features.add('Valid for ${subscription['days']} days');
    }

    // Add amount information from API
    if (subscription['amount'] != null &&
        subscription['amount'].toString().isNotEmpty) {
      features.add('Amount: \$${subscription['amount']}');
    }

    // Add plan name from API
    if (subscription['plan_name'] != null &&
        subscription['plan_name'].toString().isNotEmpty) {
      features.add('Plan: ${subscription['plan_name']}');
    }

    return features;
  }

  InputDecoration _getInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    bool? isValid,
    bool isTouched = false,
    bool hasAttemptedSubmission = false,
  }) {
    Color borderColor = const Color(0xFFE0E0E0);
    Color focusedBorderColor = const Color(0xFF1E88E5);
    Color iconColor = const Color(0xFF9E9E9E);
    Color fillColor = const Color(0xFFF5F5F5);

    // Determine field state based on validation and interaction
    if (!isTouched && !hasAttemptedSubmission) {
      // Disabled state - field not touched and no submission attempted
      borderColor = const Color(0xFFE0E0E0);
      focusedBorderColor = const Color(0xFFE0E0E0);
      iconColor = const Color(0xFF9E9E9E);
      fillColor = const Color(0xFFF5F5F5);
    } else if (isValid == true) {
      // Valid state - field is valid
      borderColor = const Color(0xFF4CAF50);
      focusedBorderColor = const Color(0xFF4CAF50);
      iconColor = const Color(0xFF4CAF50);
      fillColor = const Color(0xFF4CAF50).withOpacity(0.05);
    } else if (isValid == false) {
      // Invalid state - field has validation errors
      borderColor = const Color(0xFFF44336);
      focusedBorderColor = const Color(0xFFF44336);
      iconColor = const Color(0xFFF44336);
      fillColor = const Color(0xFFF5F5F5);
    } else {
      // Normal enabled state - field is touched but validation not yet determined
      borderColor = const Color(0xFFE0E0E0);
      focusedBorderColor = const Color(0xFF1E88E5);
      iconColor = const Color(0xFF1E88E5);
      fillColor = const Color(0xFFF9FAFB);
    }

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontFamily: AppFonts.fontFamily,
        color: const Color(0xFF9E9E9E),
      ),
      prefixIcon: Icon(prefixIcon, color: iconColor),
      suffixIcon: isValid == true && (isTouched || hasAttemptedSubmission)
          ? Icon(Icons.check_circle, color: const Color(0xFF4CAF50), size: 20)
          : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: focusedBorderColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFFF44336)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFFF44336), width: 2),
      ),
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  InputDecoration _getPasswordInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    required bool isPasswordVisible,
    required VoidCallback onToggleVisibility,
    bool? isValid,
    bool isTouched = false,
    bool hasAttemptedSubmission = false,
  }) {
    Color borderColor = const Color(0xFFE0E0E0);
    Color focusedBorderColor = const Color(0xFF1E88E5);
    Color iconColor = const Color(0xFF9E9E9E);
    Color fillColor = const Color(0xFFF5F5F5);

    // Determine field state based on validation and interaction
    if (!isTouched && !hasAttemptedSubmission) {
      // Disabled state - field not touched and no submission attempted
      borderColor = const Color(0xFFE0E0E0);
      focusedBorderColor = const Color(0xFFE0E0E0);
      iconColor = const Color(0xFF9E9E9E);
      fillColor = const Color(0xFFF5F5F5);
    } else if (isValid == true) {
      // Valid state - field is valid
      borderColor = const Color(0xFF4CAF50);
      focusedBorderColor = const Color(0xFF4CAF50);
      iconColor = const Color(0xFF4CAF50);
      fillColor = const Color(0xFF4CAF50).withOpacity(0.05);
    } else if (isValid == false) {
      // Invalid state - field has validation errors
      borderColor = const Color(0xFFF44336);
      focusedBorderColor = const Color(0xFFF44336);
      iconColor = const Color(0xFFF44336);
      fillColor = const Color(0xFFF5F5F5);
    } else {
      // Normal enabled state - field is touched but validation not yet determined
      borderColor = const Color(0xFFE0E0E0);
      focusedBorderColor = const Color(0xFF1E88E5);
      iconColor = const Color(0xFF1E88E5);
      fillColor = const Color(0xFFF9FAFB);
    }

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontFamily: AppFonts.fontFamily,
        color: const Color(0xFF9E9E9E),
      ),
      prefixIcon: Icon(prefixIcon, color: iconColor),
      suffixIcon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isValid == true && (isTouched || hasAttemptedSubmission))
            Icon(Icons.check_circle, color: const Color(0xFF4CAF50), size: 20),
          IconButton(
            icon: Icon(
              isPasswordVisible
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: iconColor,
            ),
            onPressed: onToggleVisibility,
          ),
        ],
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: focusedBorderColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFFF44336)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFFF44336), width: 2),
      ),
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  InputDecoration _getPhoneInputDecoration({
    required String hintText,
    bool? isValid,
    bool isTouched = false,
    bool hasAttemptedSubmission = false,
  }) {
    Color borderColor = const Color(0xFFE0E0E0);
    Color focusedBorderColor = const Color(0xFF1E88E5);
    Color iconColor = const Color(0xFF9E9E9E);
    Color fillColor = const Color(0xFFF5F5F5);

    // Determine field state based on validation and interaction
    if (!isTouched && !hasAttemptedSubmission) {
      // Disabled state - field not touched and no submission attempted
      borderColor = const Color(0xFFE0E0E0);
      focusedBorderColor = const Color(0xFFE0E0E0);
      iconColor = const Color(0xFF9E9E9E);
      fillColor = const Color(0xFFF5F5F5);
    } else if (isValid == true) {
      // Valid state - field is valid
      borderColor = const Color(0xFF4CAF50);
      focusedBorderColor = const Color(0xFF4CAF50);
      iconColor = const Color(0xFF4CAF50);
      fillColor = const Color(0xFF4CAF50).withOpacity(0.05);
    } else if (isValid == false) {
      // Invalid state - field has validation errors
      borderColor = const Color(0xFFF44336);
      focusedBorderColor = const Color(0xFFF44336);
      iconColor = const Color(0xFFF44336);
      fillColor = const Color(0xFFF5F5F5);
    } else {
      // Normal enabled state - field is touched but validation not yet determined
      borderColor = const Color(0xFFE0E0E0);
      focusedBorderColor = const Color(0xFF1E88E5);
      iconColor = const Color(0xFF1E88E5);
      fillColor = const Color(0xFFF9FAFB);
    }

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontFamily: AppFonts.fontFamily,
        color: const Color(0xFF9E9E9E),
      ),
      prefixIcon: Icon(Icons.phone_outlined, color: iconColor),
      suffixIcon: isValid == true && (isTouched || hasAttemptedSubmission)
          ? Icon(Icons.check_circle, color: const Color(0xFF4CAF50), size: 20)
          : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: focusedBorderColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFFF44336)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFFF44336), width: 2),
      ),
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}
