import 'package:TechXChange/app/utilities/app_api_url.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../../providers/edit_profile_provider.dart';
import '../../../providers/category_provider.dart';
import '../../../utilities/app_colors.dart';
import '../../../utilities/app_fonts.dart';
import '../../../utilities/app_camera_popup.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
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

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<CategoryProvider>(
          create: (_) {
            print('🏗️ Creating CategoryProvider instance');
            final categoryProvider = CategoryProvider();
            // Ensure categories are loaded immediately
            WidgetsBinding.instance.addPostFrameCallback((_) {
              print('🚀 PostFrameCallback: Loading categories...');
              categoryProvider.loadCategories();
            });
            return categoryProvider;
          },
        ),
        ChangeNotifierProvider<EditProfileProvider>(
          create: (context) {
            final provider = EditProfileProvider();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              provider.initializeWithCurrentData();
            });
            return provider;
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: _buildAppBar(),
        body: Consumer<EditProfileProvider>(
          builder: (context, editProfileProvider, child) {
            return AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: editProfileProvider.formKey,
                        child: Column(
                          children: [
                            _buildProfileImageSection(editProfileProvider),
                            const SizedBox(height: 20),
                            _buildPersonalInfoSection(editProfileProvider),
                            const SizedBox(height: 20),
                            _buildBusinessInfoSection(editProfileProvider),
                            const SizedBox(height: 20),
                            _buildLocationSection(editProfileProvider),
                            const SizedBox(height: 20),
                            _buildAdditionalInfoSection(editProfileProvider),
                            const SizedBox(height: 30),
                            _buildSaveButton(editProfileProvider),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.primaryColor,
      elevation: 0,
      centerTitle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'Edit Profile',
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.whiteColor,
        ),
      ),

      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryColor,
              AppColors.secondaryColor, // Add this in your AppColors
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImageSection(EditProfileProvider editProfileProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        children: [
          Text(
            'Profile Picture',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 16),
          Stack(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(60),
                  border: Border.all(
                    color: AppColors.primaryColor.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: editProfileProvider.profileImageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(60),
                        child: Image.file(
                          editProfileProvider.profileImageFile!,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            print('Error loading image: $error');
                            return Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(60),
                              ),
                              child: Icon(
                                Icons.error_outline,
                                size: 40,
                                color: AppColors.primaryColor,
                              ),
                            );
                          },
                        ),
                      )
                    : editProfileProvider.profileImagePath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(60),
                        child: Image.network(
                          AppApiUrl.imageUrl +
                              editProfileProvider.profileImagePath!,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Icon(
                        Icons.person,
                        size: 60,
                        color: AppColors.primaryColor,
                      ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: editProfileProvider.isImageLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : IconButton(
                          icon:
                              editProfileProvider.profileImageFile != null ||
                                  editProfileProvider.profileImagePath != null
                              ? const Icon(
                                  Icons.edit,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 18,
                                ),
                          onPressed:
                              editProfileProvider.isImageLoading ||
                                  !editProfileProvider.isEditable
                              ? null
                              : () => _handleImageSelection(
                                  context,
                                  editProfileProvider,
                                ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoSection(EditProfileProvider editProfileProvider) {
    return _buildSection(
      title: 'Personal Information',
      children: [
        _buildTextField(
          controller: editProfileProvider.ownerNameController,
          label: 'Full Name',
          hint: 'Enter your full name',
          validator: editProfileProvider.validateName,
          icon: Icons.person_outline,
          readOnly: !editProfileProvider.isEditable,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: editProfileProvider.emailController,
          label: 'Email Address',
          hint: 'Enter your email address',
          validator: editProfileProvider.validateEmail,
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          readOnly: true,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: editProfileProvider.phoneController,
          label: 'Phone Number',
          hint: 'Enter your phone number',
          validator: editProfileProvider.validatePhone,
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          readOnly: !editProfileProvider.isEditable,
        ),
      ],
    );
  }

  Widget _buildBusinessInfoSection(EditProfileProvider editProfileProvider) {
    return _buildSection(
      title: 'Business Information',
      children: [
        _buildTextField(
          controller: editProfileProvider.businessNameController,
          label: 'Business Name',
          hint: 'Enter your business name',
          validator: editProfileProvider.validateBusinessName,
          icon: Icons.business_outlined,
          readOnly: !editProfileProvider.isEditable,
        ),
        const SizedBox(height: 16),
        _buildBusinessTypeField(editProfileProvider),
        const SizedBox(height: 16),
        _buildDealingWithField(editProfileProvider),
      ],
    );
  }

  Widget _buildBusinessTypeField(EditProfileProvider editProfileProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Business Type',
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        const SizedBox(height: 8),

        // Business Type Dropdown with Multi-Select (Non-editable)
        GestureDetector(
          onTap: null, // Always disabled - Business Type is not editable
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.lightGreyColor.withOpacity(
                0.3,
              ), // Disabled background
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.borderColor.withOpacity(0.5),
              ), // Disabled border
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.category_outlined,
                  color: AppColors.textSecondaryColor,
                ), // Disabled icon
                const SizedBox(width: 12),
                Expanded(
                  child: editProfileProvider.selectedBusinessTypes.isNotEmpty
                      ? Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: editProfileProvider.selectedBusinessTypes
                              .map(
                                (type) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),

                                  child: Text(
                                    type,
                                    style: TextStyle(
                                      fontFamily: AppFonts.fontFamily,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          AppColors.blackColor, // Disabled text
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        )
                      : Text(
                          'Business type (read-only)',
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 16,
                            color: AppColors.textSecondaryColor,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDealingWithField(EditProfileProvider editProfileProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dealing with',
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        const SizedBox(height: 8),

        // Dealing with Dropdown with Multiple Selection
        GestureDetector(
          onTap: editProfileProvider.isEditable
              ? () => _showDealingWithDropdown(context, editProfileProvider)
              : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.inventory_outlined,
                      color: AppColors.primaryColor,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: editProfileProvider.selectedCategories.isNotEmpty
                          ? Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: editProfileProvider.selectedCategories
                                  .map((category) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.primaryColor,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            category,
                                            style: TextStyle(
                                              fontFamily: AppFonts.fontFamily,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.primaryColor,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          GestureDetector(
                                            onTap:
                                                editProfileProvider.isEditable
                                                ? () => editProfileProvider
                                                      .removeCategory(category)
                                                : null,
                                            child: Icon(
                                              Icons.close,
                                              size: 14,
                                              color: AppColors.primaryColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  })
                                  .toList(),
                            )
                          : Text(
                              'Select categories',
                              style: TextStyle(
                                fontFamily: AppFonts.fontFamily,
                                fontSize: 16,
                                color: AppColors.textSecondaryColor,
                              ),
                            ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.primaryColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationSection(EditProfileProvider editProfileProvider) {
    return _buildSection(
      title: 'Location Information',
      children: [
        _buildTextField(
          controller: editProfileProvider.addressController,
          label: 'Address',
          hint: 'Enter your complete address',
          validator: editProfileProvider.validateAddress,
          icon: Icons.location_on_outlined,
          maxLines: 2,
          readOnly: !editProfileProvider.isEditable,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: editProfileProvider.businessLocationController,
                label: 'Business Location',
                hint: 'Select location on map',
                icon: Icons.map_outlined,
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed:
                  editProfileProvider.isLoading ||
                      !editProfileProvider.isEditable
                  ? null
                  : editProfileProvider.useCurrentLocation,
              icon: editProfileProvider.isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location, size: 18),
              label: const Text('Current'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdditionalInfoSection(EditProfileProvider editProfileProvider) {
    return _buildSection(
      title: 'Additional Information',
      children: [
        Text(
          'This information helps us provide better services and connect you with relevant opportunities.',
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            color: AppColors.textSecondaryColor,
          ),
        ),
      ],
    );
  }

  void _showDealingWithDropdown(
    BuildContext context,
    EditProfileProvider editProfileProvider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MultiProvider(
        providers: [
          ChangeNotifierProvider<EditProfileProvider>.value(
            value: editProfileProvider,
          ),
          // Provide a self-contained CategoryProvider for this sheet
          ChangeNotifierProvider<CategoryProvider>(
            create: (_) => CategoryProvider(),
          ),
        ],
        child: Consumer<EditProfileProvider>(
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
                        'Select Categories',
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textColor,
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
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(),

                // Categories list (from API)
                Expanded(
                  child: Consumer<CategoryProvider>(
                    builder: (context, categoryProvider, _) {
                      final items = categoryProvider.availableCategories;
                      if (categoryProvider.isLoadingCategories) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 16),
                              Text(
                                'Loading categories...',
                                style: TextStyle(
                                  fontFamily: AppFonts.fontFamily,
                                  color: AppColors.textSecondaryColor,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      if (items.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.category_outlined,
                                size: 64,
                                color: AppColors.textSecondaryColor,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No categories found',
                                style: TextStyle(
                                  fontFamily: AppFonts.fontFamily,
                                  fontSize: 16,
                                  color: AppColors.textSecondaryColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () =>
                                    categoryProvider.loadCategories(),
                                child: Text(
                                  'Retry',
                                  style: TextStyle(
                                    fontFamily: AppFonts.fontFamily,
                                    color: AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final Map<String, dynamic> item = items[index];
                          final String name = (item['name'] ?? '').toString();
                          final bool isSelected = provider.selectedCategories
                              .contains(name);
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Checkbox(
                              value: isSelected,
                              onChanged: (bool? value) {
                                if (!provider.isEditable) return;
                                if (value == true) {
                                  provider.addCategory(name);
                                } else {
                                  provider.removeCategory(name);
                                }
                              },
                              activeColor: AppColors.primaryColor,
                            ),
                            title: Text(
                              name,
                              style: TextStyle(
                                fontFamily: AppFonts.fontFamily,
                                fontSize: 16,
                                color: AppColors.textColor,
                              ),
                            ),
                            onTap: () {
                              print(
                                'Category tapped: "$name", isSelected: $isSelected',
                              );
                              if (!provider.isEditable) return;
                              if (isSelected) {
                                provider.removeCategory(name);
                                print("Removed Category: $name");
                              } else {
                                provider.addCategory(name);
                                print("Added Category: $name");
                                print(
                                  "Current selected categories: ${provider.selectedCategories}",
                                );
                              }
                            },
                          );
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

  void _handleImageSelection(
    BuildContext context,
    EditProfileProvider editProfileProvider,
  ) async {
    print('Opening image source dialog...');
    final File? selectedImage = await context.showImageSourceDialog();
    print('Selected image: ${selectedImage?.path}');
    if (selectedImage != null) {
      print('Setting profile image file...');
      editProfileProvider.setProfileImageFile(selectedImage);
      print(
        'Profile image file set. Provider state: ${editProfileProvider.profileImageFile?.path}',
      );
    } else {
      print('No image selected from dialog');
    }
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      style: TextStyle(
        fontFamily: AppFonts.fontFamily,
        fontSize: 16,
        color: AppColors.textColor,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.errorColor, width: 2),
        ),
        filled: true,
        fillColor: readOnly
            ? AppColors.lightGreyColor.withOpacity(0.3)
            : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

  Widget _buildSaveButton(EditProfileProvider editProfileProvider) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: editProfileProvider.isSaving
            ? null
            : () {
                if (!editProfileProvider.isEditable) {
                  editProfileProvider.toggleEditMode();
                } else {
                  editProfileProvider.saveProfile(context);
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: editProfileProvider.isSaving
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                editProfileProvider.isEditable
                    ? 'Save Changes'
                    : 'Edit Profile',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
