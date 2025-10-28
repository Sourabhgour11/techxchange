import 'package:TechXChange/app/utilities/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../providers/edit_product_provider.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_languages.dart';
import '../../utilities/app_Images.dart';
import '../../utilities/app_snackbar.dart';
import '../add product/app_product_api.dart';

class EditProductScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isEditMode = false; // Track edit mode state

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Set the root context for AppSnackbar fallback
    AppSnackbar.setRootContext(context);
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
    // Clear the root context when disposing
    AppSnackbar.clearRootContext();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final p = EditProductProvider();
        print("Product : ${widget.product}");
        // Initialize with existing product data
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          p.initializeWithProductData(widget.product);
          // Set the product ID for editing
          if (widget.product['product_id'] != null) {
            p.setEditingProductId(widget.product['product_id'].toString());
          }
          await p.loadCategories(context);
          // Load brands for the selected category if available
          if (p.selectedCategory != null && p.selectedCategory!.isNotEmpty) {
            await p.loadBrandsForCategoryName(p.selectedCategory!);
          }
        });
        return p;
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: _buildAppBar(),
        body: Consumer<EditProductProvider>(
          builder: (context, editProductProvider, child) {
            return AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 20),
                          _buildExistingImagesSection(editProductProvider),
                          const SizedBox(height: 20),
                          _buildProductForm(editProductProvider),
                          const SizedBox(height: 20),
                        ],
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
      useDefaultSemanticsOrder: false,
      automaticallyImplyLeading: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      title: Text(
        AppLanguages.editProduct,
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
            colors: AppColors.purpleGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: AppColors.whiteColor),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildHeader() {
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
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Icon(
              Icons.edit_outlined,
              size: 40,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Edit Product',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF212121),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Update your product information and make it more attractive to buyers',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 16,
              color: const Color(0xFF616161),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildExistingImagesSection(EditProductProvider provider) {
    if (provider.existingImageUrls.isEmpty) {
      return const SizedBox.shrink();
    }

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
          Row(
            children: [
              Icon(
                Icons.photo_library_outlined,
                color: AppColors.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Existing Images (${provider.existingImageUrls.length})',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'These are the current images of your product. You can remove them if needed.',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 14,
              color: AppColors.textSecondaryColor,
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: provider.existingImageUrls.asMap().entries.map((entry) {
                int index = entry.key;
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _buildExistingImageItem(provider, index),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductForm(EditProductProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24),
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
      constraints: const BoxConstraints(maxWidth: 1200),
      width: double.infinity,
      child: Form(
        key: provider.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductCard(provider),

            const SizedBox(height: 24),

            // Success and error messages
            if (provider.successMessage != null)
              _buildSuccessMessage(provider.successMessage!),

            if (provider.errorMessage != null)
              _buildErrorMessage(provider.errorMessage!),

            const SizedBox(height: 20),

            // Action buttons
            _buildActionButtons(provider),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(EditProductProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image section at the top
          _buildImageUploadSection(provider),
          const SizedBox(height: 20),
          // Category
          Builder(
            builder: (context) {
              print('Selected category: ${provider.selectedCategory}');
              print('Available categories: ${provider.availableCategories}');

              // Handle null, empty, or "NA" values
              String? selectedCategory = provider.selectedCategory;
              if (selectedCategory == null ||
                  selectedCategory.isEmpty ||
                  selectedCategory.toLowerCase() == 'na') {
                selectedCategory = null;
              }

              // Filter out null, empty, or "NA" values from available categories
              final List<String> validCategories = provider.availableCategories
                  .where(
                    (category) =>
                        category.isNotEmpty &&
                        category.toLowerCase() != 'na' &&
                        category.toLowerCase() != 'null',
                  )
                  .toList();

              // Add "Others" option if not already present
              if (!validCategories.contains('Others')) {
                validCategories.add('Others');
              }

              print('Valid categories: $validCategories');
              print('Selected category after filtering: $selectedCategory');

              // Ensure selected category exists in valid categories
              if (selectedCategory != null &&
                  !validCategories.contains(selectedCategory)) {
                selectedCategory = null;
              }

              return _buildDropdownFieldWithRedAsterisk(
                value: selectedCategory,
                label: 'Category',
                hint: 'Select category',
                icon: Icons.category_outlined,
                items: validCategories.map((category) {
                  print('Category item: $category');
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null && value.isNotEmpty) {
                    provider.selectCategory(value);
                    // Clear category error when user selects a category
                    provider.clearFieldError('category');
                  }
                },
                isValid: !provider.hasFieldError('category'),
                provider: provider,
              );
            },
          ),
          const SizedBox(height: 16),
          // Custom Category Field (shown when "Others" is selected)
          if (provider.isOtherCategorySelected) ...[
            _buildCustomCategoryField(provider),
            const SizedBox(height: 16),
          ],
          // Product Name
          _buildTextFieldWithRedAsterisk(
            controller: provider.productNameController,
            label: 'Product Name',
            hint: 'Enter product name',
            icon: Icons.inventory_2_outlined,
            isValid: !provider.hasFieldError('name'),
            provider: provider,
          ),
          const SizedBox(height: 16),

          // Brand Name (Dropdown)
          _buildBrandDropdown(provider),
          const SizedBox(height: 16),
          // Custom Brand Field (shown when "Other" is selected)
          if (provider.isOtherBrandSelected) ...[
            _buildCustomBrandField(provider),
            const SizedBox(height: 16),
          ],
          // Specification
          _buildTextFieldWithRedAsterisk(
            controller: provider.specificationController,
            label: 'Specification',
            hint: 'Enter product specification',
            icon: Icons.description_outlined,
            keyboardType: TextInputType.multiline,
            maxLines: 3,
            isValid: !provider.hasFieldError('specification'),
            provider: provider,
          ),
          const SizedBox(height: 16),
          // Description
          _buildTextFieldWithRedAsterisk(
            controller: provider.descriptionController,
            label: 'Description',
            hint: 'Enter product description',
            icon: Icons.description_outlined,
            maxLines: 3,
            isValid: !provider.hasFieldError('description'),
            provider: provider,
          ),
          const SizedBox(height: 16),
          _buildTextFieldWithRedAsterisk(
            controller: provider.priceController,
            label: 'Price',
            hint: '0.00',
            keyboardType: TextInputType.number,
            prefix: AppConstants.currency,
            isValid: !provider.hasFieldError('price'),
            provider: provider,
          ),
          const SizedBox(height: 16),
          _buildTextFieldWithRedAsterisk(
            controller: provider.minOrderQtyController,
            label: 'Minimum order quantity',
            hint: 'Enter minimum order quantity',
            icon: Icons.confirmation_number_outlined,
            keyboardType: TextInputType.number,
            isValid: !provider.hasFieldError('minOrder'),
            provider: provider,
          ),
          const SizedBox(height: 16),
          _buildTextFieldWithRedAsterisk(
            controller: provider.availableQtyController,
            label: 'Available quantity',
            hint: 'Enter available quantity',
            icon: Icons.inventory_outlined,
            keyboardType: TextInputType.number,
            isValid: !provider.hasFieldError('availableQty'),
            provider: provider,
          ),
          const SizedBox(height: 16),
          // Show Price on Product toggle
          _buildShowPriceToggle(provider),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSuccessMessage(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF4CAF50), width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: const Color(0xFF4CAF50), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                color: const Color(0xFF2E7D32),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE57373), width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: const Color(0xFFE57373), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                color: const Color(0xFFC62828),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextFieldWithRedAsterisk({
    required TextEditingController controller,
    required String label,
    required String hint,
    IconData? icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? prefix,
    bool isValid = true,
    required EditProductProvider provider,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '$label ',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              TextSpan(
                text: '*',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          enabled: _isEditMode,
          onChanged: (value) {
            // Clear field errors when user starts typing
            if (value.trim().isNotEmpty) {
              // Determine field name based on controller
              if (controller == provider.productNameController) {
                provider.clearFieldError('name');
              } else if (controller == provider.specificationController) {
                provider.clearFieldError('specification');
              } else if (controller == provider.descriptionController) {
                provider.clearFieldError('description');
              } else if (controller == provider.priceController) {
                provider.clearFieldError('price');
              } else if (controller == provider.minOrderQtyController) {
                provider.clearFieldError('minOrder');
              } else if (controller == provider.availableQtyController) {
                provider.clearFieldError('availableQty');
              }
            }
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: AppFonts.fontFamily,
              color: AppColors.textSecondaryColor,
            ),
            prefixIcon: icon != null
                ? Icon(icon, color: AppColors.primaryColor)
                : null,
            prefixText: prefix,
            prefixStyle: TextStyle(
              fontFamily: AppFonts.fontFamily,
              color: AppColors.primaryColor,
              fontWeight: FontWeight.bold,
            ),
            filled: true,
            fillColor: _isEditMode
                ? AppColors.backgroundColor
                : Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isValid
                    ? AppColors.primaryColor.withOpacity(0.2)
                    : Colors.red.withOpacity(0.8),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isValid
                    ? AppColors.primaryColor.withOpacity(0.2)
                    : Colors.red.withOpacity(0.8),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isValid ? AppColors.primaryColor : Colors.red,
                width: 2,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownFieldWithRedAsterisk({
    required String? value,
    required String label,
    required String hint,
    required IconData icon,
    required List<DropdownMenuItem<String>> items,
    required Function(String?) onChanged,
    bool isValid = true,
    required EditProductProvider provider,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '$label ',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              TextSpan(
                text: '*',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: AppFonts.fontFamily,
              color: AppColors.textSecondaryColor,
            ),
            prefixIcon: Icon(icon, color: AppColors.primaryColor),
            filled: true,
            fillColor: _isEditMode
                ? AppColors.backgroundColor
                : Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isValid
                    ? AppColors.primaryColor.withOpacity(0.2)
                    : Colors.red.withOpacity(0.8),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isValid
                    ? AppColors.primaryColor.withOpacity(0.2)
                    : Colors.red.withOpacity(0.8),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isValid ? AppColors.primaryColor : Colors.red,
                width: 2,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          items: items,
          onChanged: _isEditMode
              ? (newValue) {
                  onChanged(newValue);
                  // Clear category error when user selects a category
                  if (newValue != null && newValue.isNotEmpty) {
                    provider.clearFieldError('category');
                  }
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildBrandDropdown(EditProductProvider provider) {
    final List<Brand> brands = provider.availableBrands;

    print('Available brands count: ${brands.length}');
    print('Brand names: ${brands.map((b) => b.name).toList()}');

    // Filter out null, empty, or "NA" values from brands
    final List<Brand> validBrands = brands
        .where(
          (brand) =>
              brand.name.isNotEmpty &&
              brand.name.toLowerCase() != 'na' &&
              brand.name.toLowerCase() != 'null',
        )
        .toList();

    // Remove duplicates based on brand name to prevent dropdown assertion error
    final Map<String, Brand> uniqueBrands = {};
    for (final brand in validBrands) {
      if (!uniqueBrands.containsKey(brand.name)) {
        uniqueBrands[brand.name] = brand;
      } else {
        print('Duplicate brand found: ${brand.name}');
      }
    }

    // Add "Other" option if not already present
    if (!uniqueBrands.containsKey('Other')) {
      uniqueBrands['Other'] = Brand(id: '0', name: 'Other');
    }

    final List<Brand> uniqueBrandList = uniqueBrands.values.toList();

    print('Valid brands count: ${validBrands.length}');
    print('Unique brands count: ${uniqueBrandList.length}');
    print('Unique brand names: ${uniqueBrandList.map((b) => b.name).toList()}');

    print('Selected brand from provider: ${provider.selectedBrand}');

    // Handle null, empty, or "NA" values for selected brand
    String? selectedBrandName = provider.selectedBrand;
    if (selectedBrandName == null ||
        selectedBrandName.isEmpty ||
        selectedBrandName.toLowerCase() == 'na') {
      selectedBrandName = null;
    }

    final Brand? selected = selectedBrandName != null
        ? uniqueBrandList.firstWhere(
            (b) => b.name == selectedBrandName,
            orElse: () => Brand(id: '0', name: 'Other'),
          )
        : null;

    print('Selected brand object: $selected');
    print('Selected brand name: ${selected?.name}');
    print('Selected brand id: ${selected?.id}');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Brand Name',
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<Brand>(
          value:
              selected != null &&
                  uniqueBrandList.any((b) => b.id == selected.id)
              ? selected
              : null,
          decoration: InputDecoration(
            hintText: 'Select Brand',
            hintStyle: TextStyle(
              fontFamily: AppFonts.fontFamily,
              color: AppColors.textSecondaryColor,
            ),
            prefixIcon: Icon(
              Icons.business_outlined,
              color: AppColors.primaryColor,
            ),
            filled: true,
            fillColor: _isEditMode
                ? AppColors.backgroundColor
                : Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.primaryColor.withOpacity(0.2),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.primaryColor.withOpacity(0.2),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          items: uniqueBrandList.map((brand) {
            return DropdownMenuItem<Brand>(
              value: brand,
              child: Text(
                brand.name,
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  color: const Color(0xFF212121),
                ),
              ),
            );
          }).toList(),
          onChanged: _isEditMode
              ? (Brand? brand) {
                  if (brand != null) {
                    provider.brandController.text = brand.name;
                    provider.selectBrand(brand.name);
                  }
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildImageUploadSection(EditProductProvider provider) {
    // Check if images are valid (either existing images or new images)
    final bool hasImages =
        provider.productImages.isNotEmpty ||
        provider.existingImageUrls.isNotEmpty;

    // Check if there's a field error for images
    final bool hasImageError = provider.hasFieldError('images');

    print('Image section - Product images: ${provider.productImages.length}');
    print(
      'Image section - Existing image URLs: ${provider.existingImageUrls.length}',
    );
    print('Image section - Has images: $hasImages');
    print('Image section - Has image error: $hasImageError');
    print('Image section - Existing URLs: ${provider.existingImageUrls}');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Add New Images ',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              TextSpan(
                text: '*',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Upload clear, high-quality images of your product',
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 12,
            color: AppColors.textSecondaryColor,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasImageError
                  ? Colors.red.withOpacity(0.8)
                  : hasImages
                  ? AppColors.primaryColor.withOpacity(0.2)
                  : Colors.red.withOpacity(0.8),
              style: BorderStyle.solid,
            ),
          ),
          child:
              (provider.productImages.isEmpty &&
                  provider.existingImageUrls.isEmpty)
              ? _buildEmptyImageState(provider)
              : _buildImageGrid(provider),
        ),
      ],
    );
  }

  Widget _buildEmptyImageState(EditProductProvider provider) {
    return InkWell(
      onTap: () => _showImageSourceDialog(provider),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.primaryColor.withOpacity(0.3),
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 32,
              color: AppColors.primaryColor.withOpacity(0.6),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap to add images',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 12,
                color: AppColors.primaryColor.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGrid(EditProductProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // New Images Section
        if (provider.productImages.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              'New Images (${provider.productImages.length})',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                ...provider.productImages.asMap().entries.map((entry) {
                  int index = entry.key;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _buildImageItem(provider, index),
                  );
                }),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildAddImageButton(provider),
                ),
              ],
            ),
          ),
        ] else ...[
          // Show add button when no new images
          Padding(
            padding: const EdgeInsets.all(8),
            child: _buildAddImageButton(provider),
          ),
        ],
      ],
    );
  }

  Widget _buildAddImageButton(EditProductProvider provider) {
    return InkWell(
      onTap: () => _showImageSourceDialog(provider),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.primaryColor.withOpacity(0.3),
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo, color: AppColors.primaryColor, size: 18),
            const SizedBox(height: 2),
            Text(
              'Add',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 7,
                color: AppColors.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExistingImageItem(EditProductProvider provider, int index) {
    return Stack(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[200],
            border: Border.all(
              color: AppColors.greyColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildNetworkImageWithErrorHandling(
              provider.existingImageUrls[index],
            ),
          ),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: GestureDetector(
            onTap: () => _removeExistingImage(provider, index),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImageItem(EditProductProvider provider, int index) {
    return Stack(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[200],
            border: Border.all(
              color: AppColors.primaryColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildImageWithErrorHandling(provider.productImages[index]),
          ),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: GestureDetector(
            onTap: () => provider.removeProductImage(index),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNetworkImageWithErrorHandling(String imageUrl) {
    print('Loading network image: $imageUrl');
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          print('Network image loaded successfully: $imageUrl');
          return child;
        }
        print(
          'Loading network image progress: ${loadingProgress.cumulativeBytesLoaded}/${loadingProgress.expectedTotalBytes}',
        );
        return _buildImagePlaceholder(
          showLoading: true,
          progress:
              loadingProgress.cumulativeBytesLoaded /
              (loadingProgress.expectedTotalBytes ?? 1),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        print("Network image error for URL $imageUrl: $error");
        print("Stack trace: $stackTrace");
        return _buildImagePlaceholder(showError: true);
      },
    );
  }

  Widget _buildImageWithErrorHandling(File imageFile) {
    try {
      // Check if file exists
      if (!imageFile.existsSync()) {
        return _buildImagePlaceholder(showError: true);
      }

      return Image.file(
        imageFile,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          print("Image file error: $error");
          return _buildImagePlaceholder(showError: true);
        },
      );
    } catch (e) {
      print("Image loading exception: $e");
      return _buildImagePlaceholder(showError: true);
    }
  }

  Widget _buildImagePlaceholder({
    bool showLoading = false,
    bool showError = false,
    double? progress,
  }) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.grey[200],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (showLoading) ...[
            CircularProgressIndicator(
              value: progress,
              color: AppColors.primaryColor,
              strokeWidth: 2,
            ),
            const SizedBox(height: 8),
            Text(
              'Loading...',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 12,
                color: AppColors.textSecondaryColor,
              ),
            ),
          ] else if (showError) ...[
            // Use AppImages.categoryPlaceholder for errors
            Image.asset(
              AppImages.categoryPlaceholder,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),

            // Fallback to icon if asset fails to load
          ] else ...[
            // Use AppImages.categoryPlaceholder for empty state
            Image.asset(
              AppImages.categoryPlaceholder,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to icon if asset fails to load
                return Icon(
                  Icons.image_not_supported_outlined,
                  color: Colors.grey[400],
                  size: 30,
                );
              },
            ),
            const SizedBox(height: 4),
            Text(
              'No Image',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 10,
                color: Colors.grey[500],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showImageSourceDialog(EditProductProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: Icon(Icons.camera_alt, color: AppColors.primaryColor),
              title: Text(
                'Take Photo',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () {
                _pickImageFromCamera(provider);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, color: AppColors.primaryColor),
              title: Text(
                'Choose from Gallery',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () {
                _pickImagesFromGallery(provider);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImageFromCamera(EditProductProvider provider) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        provider.addProductImage(File(image.path));
      }
    } catch (e) {
      print('Error picking image from camera: $e');
    }
  }

  Future<void> _pickImagesFromGallery(EditProductProvider provider) async {
    try {
      final ImagePicker picker = ImagePicker();
      final List<XFile> images = await picker.pickMultiImage();
      if (images.isNotEmpty) {
        for (XFile image in images) {
          if (provider.productImages.length < 10) {
            provider.addProductImage(File(image.path));
          }
        }
      }
    } catch (e) {
      print('Error picking images from gallery: $e');
    }
  }

  void _removeExistingImage(EditProductProvider provider, int index) async {
    // Get the image ID for this index
    if (index < provider.existingImageIds.length) {
      final String imageId = provider.existingImageIds[index];
      print('Removing existing image at index $index with ID: $imageId');

      // Call the API to delete the image from server
      final success = await provider.deleteExistingImage(context, imageId);

      if (success) {
        // If API call was successful, remove from local lists
        provider.removeExistingImageUrl(index);
      }
      // If API call failed, the error message is already shown via snackbar
    } else {
      print('No image ID found for index $index');
      // Fallback: just remove locally if no ID available
      provider.removeExistingImageUrl(index);
    }
  }

  void _showDeleteConfirmationDialog(EditProductProvider provider) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 24),
              const SizedBox(width: 8),
              Text(
                'Delete Product',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to delete this product?',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 16,
                  color: AppColors.textColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This action cannot be undone.',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  color: AppColors.textSecondaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondaryColor,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _deleteProduct(provider, provider.editingProductId!);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              child: Text(
                'Delete',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionButtons(EditProductProvider provider) {
    return Column(
      children: [
        // Update/Edit Button
        Container(
          height: 60,
          decoration: BoxDecoration(
            gradient: provider.isPostLoading
                ? LinearGradient(
                    colors: [
                      AppColors.primaryColor.withOpacity(0.6),
                      AppColors.primaryColor.withOpacity(0.4),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [AppColors.primaryColor, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryColor.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 0,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: provider.isPostLoading
                  ? null
                  : () {
                      if (_isEditMode) {
                        _updateProduct(provider);
                      } else {
                        setState(() {
                          _isEditMode = true;
                        });
                      }
                    },
              borderRadius: BorderRadius.circular(16),
              child: Center(
                child: provider.isPostLoading
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Updating...',
                            style: TextStyle(
                              fontFamily: AppFonts.fontFamily,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isEditMode ? Icons.update : Icons.edit,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isEditMode ? 'Update Product' : 'Edit Product',
                            style: TextStyle(
                              fontFamily: AppFonts.fontFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Delete Button
        Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.withOpacity(0.3), width: 1),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showDeleteConfirmationDialog(provider),
              borderRadius: BorderRadius.circular(12),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.delete_outline, color: Colors.red, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'Delete Product',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Safe method to show snackbar with fallback
  void _showSafeSnackbar(String message, {bool isError = false}) {
    if (!mounted || !context.mounted) return;

    try {
      // Use the safe method that always uses ScaffoldMessenger
      AppSnackbar.showSafe(
        context,
        message: message,
        type: isError ? SnackBarType.error : SnackBarType.warning,
      );
    } catch (e) {
      print('Error showing safe snackbar: $e');
    }
  }

  void _updateProduct(EditProductProvider provider) async {
    // Validate individual fields and show field-level errors
    bool isValid = _validateIndividualFields(provider);

    if (isValid) {
      print('Validation passed, calling updateProduct...');
      final success = await provider.updateProduct(context);
      print('Update product result: $success');

      if (mounted && success) {
        print(
          'Product updated successfully, navigating back with result: true',
        );
        Navigator.pop(context, true); // Return true to indicate success
      } else {
        print('Product update failed or widget not mounted');
      }
    } else {
      // Show validation error using safe snackbar method
      print('Validation failed');
      _showSafeSnackbar('Please fill in all required fields correctly.');
    }
  }

  Future<void> _deleteProduct(EditProductProvider provider, String id) async {
    final success = await provider.deleteProduct(context, id);
    if (mounted && context.mounted) {
      if (success) {
        // Show success message
        _showSafeSnackbar('Product deleted successfully!');
        // Navigate back with success indicator
        Navigator.pop(context, 'deleted');
      } else {
        // Show error message
        _showSafeSnackbar(
          'Failed to delete product. Please try again.',
          isError: true,
        );
      }
    }
  }

  bool _validateIndividualFields(EditProductProvider provider) {
    bool isValid = true;

    // Validate Product Name
    if (provider.productNameController.text.trim().isEmpty) {
      provider.setFieldError('name', 'Product name is required');
      isValid = false;
    } else {
      provider.clearFieldError('name');
    }

    // Validate Category
    if (provider.selectedCategory == null ||
        provider.selectedCategory!.isEmpty) {
      provider.setFieldError('category', 'Category is required');
      isValid = false;
    } else {
      provider.clearFieldError('category');
    }

    // Validate Specification
    if (provider.specificationController.text.trim().isEmpty) {
      provider.setFieldError('specification', 'Specification is required');
      isValid = false;
    } else {
      provider.clearFieldError('specification');
    }

    // Validate Description
    if (provider.descriptionController.text.trim().isEmpty) {
      provider.setFieldError('description', 'Description is required');
      isValid = false;
    } else {
      provider.clearFieldError('description');
    }

    // Validate Price
    final String priceText = provider.priceController.text.trim();
    final int? priceVal = int.tryParse(priceText);
    if (priceText.isEmpty || priceVal == null || priceVal <= 0) {
      provider.setFieldError('price', 'Valid price is required');
      isValid = false;
    } else {
      provider.clearFieldError('price');
    }

    // Validate Minimum Order Quantity
    final String minOrderText = provider.minOrderQtyController.text.trim();
    final int? minOrderVal = int.tryParse(minOrderText);
    if (minOrderText.isEmpty || minOrderVal == null || minOrderVal <= 0) {
      provider.setFieldError(
        'minOrder',
        'Valid minimum order quantity is required',
      );
      isValid = false;
    } else {
      provider.clearFieldError('minOrder');
    }

    // Validate Available Quantity
    final String availableQtyText = provider.availableQtyController.text.trim();
    final int? availableQtyVal = int.tryParse(availableQtyText);
    if (availableQtyText.isEmpty ||
        availableQtyVal == null ||
        availableQtyVal <= 0) {
      provider.setFieldError(
        'availableQty',
        'Valid available quantity is required',
      );
      isValid = false;
    } else {
      provider.clearFieldError('availableQty');
    }

    // Validate Images
    if (provider.productImages.isEmpty && provider.existingImageUrls.isEmpty) {
      provider.setFieldError(
        'images',
        'At least one product image is required',
      );
      isValid = false;
    } else {
      provider.clearFieldError('images');
    }

    // Validate Custom Category if Others is selected
    if (provider.selectedCategory == 'Others') {
      if (provider.customCategoryController.text.trim().isEmpty) {
        provider.setFieldError(
          'customCategory',
          'Custom category name is required',
        );
        isValid = false;
      } else {
        provider.clearFieldError('customCategory');
      }
    }

    // Validate Custom Brand if Other is selected
    if (provider.isOtherBrandSelected) {
      if (provider.customBrandController.text.trim().isEmpty) {
        provider.setFieldError('customBrand', 'Custom brand name is required');
        isValid = false;
      } else {
        provider.clearFieldError('customBrand');
      }
    }

    return isValid;
  }

  Widget _buildCustomCategoryField(EditProductProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Custom Category ',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              TextSpan(
                text: '*',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: provider.customCategoryController,
          enabled: _isEditMode,
          onChanged: (value) {
            provider.setCustomCategorySingle(value);
            // Clear custom category error when user types
            if (value.trim().isNotEmpty) {
              provider.clearFieldError('customCategory');
            }
          },
          decoration: InputDecoration(
            hintText: 'Enter custom category name...',
            hintStyle: TextStyle(
              fontFamily: AppFonts.fontFamily,
              color: AppColors.textSecondaryColor,
            ),
            prefixIcon: Icon(
              Icons.category_outlined,
              color: AppColors.primaryColor,
            ),
            filled: true,
            fillColor: _isEditMode
                ? AppColors.backgroundColor
                : Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: provider.hasFieldError('customCategory')
                    ? Colors.red.withOpacity(0.8)
                    : AppColors.primaryColor.withOpacity(0.2),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: provider.hasFieldError('customCategory')
                    ? Colors.red.withOpacity(0.8)
                    : AppColors.primaryColor.withOpacity(0.2),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: provider.hasFieldError('customCategory')
                    ? Colors.red
                    : AppColors.primaryColor,
                width: 2,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomBrandField(EditProductProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Custom Brand ',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              TextSpan(
                text: '*',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: provider.customBrandController,
          enabled: _isEditMode,
          onChanged: (value) {
            provider.setCustomBrandSingle(value);
            // Clear custom brand error when user types
            if (value.trim().isNotEmpty) {
              provider.clearFieldError('customBrand');
            }
          },
          decoration: InputDecoration(
            hintText: 'Enter custom brand name...',
            hintStyle: TextStyle(
              fontFamily: AppFonts.fontFamily,
              color: AppColors.textSecondaryColor,
            ),
            prefixIcon: Icon(
              Icons.business_outlined,
              color: AppColors.primaryColor,
            ),
            filled: true,
            fillColor: _isEditMode
                ? AppColors.backgroundColor
                : Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: provider.hasFieldError('customBrand')
                    ? Colors.red.withOpacity(0.8)
                    : AppColors.primaryColor.withOpacity(0.2),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: provider.hasFieldError('customBrand')
                    ? Colors.red.withOpacity(0.8)
                    : AppColors.primaryColor.withOpacity(0.2),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: provider.hasFieldError('customBrand')
                    ? Colors.red
                    : AppColors.primaryColor,
                width: 2,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShowPriceToggle(EditProductProvider provider) {
    // Get the current price status from the provider
    final bool currentPriceStatus = provider.showPriceOnDetails;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.visibility_outlined,
            color: AppColors.primaryColor,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Show Price on Product Details',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),
          ),
          Switch(
            value: currentPriceStatus,
            onChanged: _isEditMode
                ? (value) {
                    provider.setShowPriceOnDetails(value);
                    setState(() {});
                  }
                : null,
            activeColor: AppColors.primaryColor,
            inactiveThumbColor: Colors.grey[400],
            inactiveTrackColor: Colors.grey[300],
          ),
        ],
      ),
    );
  }
}
