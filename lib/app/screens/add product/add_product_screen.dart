import 'package:TechXChange/app/utilities/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../providers/add_product_provider.dart';
import '../../utilities/app_button.dart';
import '../../widgets/subscription.dart';
import 'app_product_api.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_bottom_bar.dart';
import '../../utilities/app_routes.dart';
import '../../utilities/app_camera_popup.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isCardView = true; // Default to spacious card view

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
    return ChangeNotifierProvider(
      create: (context) {
        final p = AddProductProvider();
        // Load subscription limits and categories
        // ignore: use_build_context_synchronously
        Future.microtask(() async {
          await p.loadSubscriptionLimits();
          p.loadCategories(context);
        });
        return p;
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: _buildAppBar(),
        body: Consumer<AddProductProvider>(
          builder: (context, addProductProvider, child) {
            return AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: AppConstants.isSubscribed == 0
                          ? Center(child: buildSubscriptionState(context))
                          : Column(
                              children: [
                                _buildHeader(),
                                const SizedBox(height: 30),
                                _buildProductForm(addProductProvider),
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
        bottomNavigationBar: Consumer<BottomBarProvider>(
          builder: (context, bottomBarProvider, child) {
            return AppBottomBar(
              currentIndex: 2, // Add Product index
              onTap: (index) {
                bottomBarProvider.setCurrentIndex(index);
                bottomBarProvider.navigateToRoute(
                  context,
                  _getRouteForIndex(index),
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
        'Add Product',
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
              Icons.add_photo_alternate_outlined,
              size: 40,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Add New Product',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF212121),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Fill in the details to add your product',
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

  Widget _buildProductForm(AddProductProvider addProductProvider) {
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
        key: addProductProvider.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Layout toggle
            _buildLayoutToggle(),
            const SizedBox(height: 16),

            // Multi-product form (Card view or Table view)
            _isCardView
                ? _buildProductsCards(addProductProvider)
                : Column(
                    children: [
                      _buildProductsTable(addProductProvider),
                      if (addProductProvider.productCount < 10) ...[
                        const SizedBox(height: 16),
                        _buildAddMoreProductButton(addProductProvider),
                      ],
                    ],
                  ),
            const SizedBox(height: 24),

            // Success messages only (no error messages)
            if (addProductProvider.successMessage != null)
              _buildSuccessMessage(addProductProvider.successMessage!),

            const SizedBox(height: 20),

            // Draft management buttons
            _buildDraftManagementButtons(addProductProvider),

            const SizedBox(height: 16),

            // Action buttons
            SizedBox(
              width: MediaQuery.of(context).size.width * 90 / 100,
              child: _buildActionButtons(addProductProvider),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsTable(AddProductProvider provider) {
    final headerStyle = TextStyle(
      fontFamily: AppFonts.fontFamily,
      fontWeight: FontWeight.w700,
      color: AppColors.textColor,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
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
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: 1600),
          child: DataTable(
            columnSpacing: 24,
            headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
            columns: [
              DataColumn(label: Text('#', style: headerStyle)),
              DataColumn(label: Text('Category', style: headerStyle)),
              DataColumn(label: Text('Custom Category', style: headerStyle)),
              DataColumn(label: Text('Images', style: headerStyle)),
              DataColumn(label: Text('Product Name', style: headerStyle)),
              DataColumn(label: Text('Brand Name', style: headerStyle)),
              DataColumn(label: Text('Custom Brand', style: headerStyle)),
              DataColumn(label: Text('Specification', style: headerStyle)),
              DataColumn(label: Text('Description', style: headerStyle)),
              DataColumn(label: Text('Price', style: headerStyle)),
              DataColumn(label: Text('Show Price', style: headerStyle)),
              DataColumn(label: Text('Min Order Qty', style: headerStyle)),
              DataColumn(label: Text('Available Qty', style: headerStyle)),
              DataColumn(label: Text('Actions', style: headerStyle)),
            ],
            rows: List<DataRow>.generate(provider.productCount, (row) {
              final entry = provider.products.length > row
                  ? provider.products[row]
                  : null;
              return DataRow(
                cells: [
                  DataCell(Text('${row + 1}')),
                  DataCell(_tableCategoryDropdown(provider, row, entry)),
                  DataCell(
                    entry?.isOtherCategorySelected == true
                        ? _tableCustomCategoryField(provider, row, entry)
                        : const SizedBox.shrink(),
                  ),
                  DataCell(_imagesCell(provider, row, entry)),
                  DataCell(
                    _tableTextField(
                      entry?.nameController,
                      'Name',
                      isValid: entry?.isNameValid ?? true,
                      productEntry: entry,
                      fieldName: 'name',
                    ),
                  ),
                  DataCell(_tableDropdownBrand(provider, row, entry)),
                  DataCell(
                    entry?.isOtherBrandSelected == true
                        ? _tableCustomBrandField(provider, row, entry)
                        : const SizedBox.shrink(),
                  ),
                  DataCell(
                    _tableMultilineField(
                      entry?.specController,
                      'Specification',
                      isValid: entry?.isSpecValid ?? true,
                      productEntry: entry,
                      fieldName: 'specification',
                    ),
                  ),
                  DataCell(
                    _tableMultilineField(
                      entry?.descriptionController,
                      'Description',
                      isValid: entry?.isDescriptionValid ?? true,
                      productEntry: entry,
                      fieldName: 'description',
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: 160,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _tableTextField(
                            entry?.priceController,
                            '0.00',
                            keyboardType: TextInputType.number,
                            isValid: entry?.isPriceValid ?? true,
                          ),

                          // const SizedBox(height: 4),
                        ],
                      ),
                    ),
                  ),
                  DataCell(_tablePriceDisplayCheckbox(provider, row, entry)),
                  DataCell(
                    _tableTextField(
                      entry?.minOrderQtyController,
                      'e.g. 5',
                      keyboardType: TextInputType.number,
                      isValid: entry?.isMinOrderValid ?? true,
                    ),
                  ),
                  DataCell(
                    _tableTextField(
                      entry?.availableQtyController,
                      'e.g. 100',
                      keyboardType: TextInputType.number,
                      isValid: entry?.isQuantityValid ?? true,
                    ),
                  ),
                  DataCell(
                    provider.productCount > 1
                        ? IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => provider.removeProductEntry(row),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildLayoutToggle() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isCompact = constraints.maxWidth < 360;
        final EdgeInsets chipPadding = EdgeInsets.symmetric(
          horizontal: isCompact ? 10 : 16,
          vertical: isCompact ? 8 : 12,
        );
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE0E0E0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 8 : 12,
            vertical: isCompact ? 6 : 8,
          ),
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: _toggleChip(
                    selected: _isCardView,
                    icon: Icons.view_agenda_rounded,
                    label: 'Card view',
                    onTap: () => setState(() => _isCardView = true),
                    padding: chipPadding,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Center(
                  child: _toggleChip(
                    selected: !_isCardView,
                    icon: Icons.grid_on_rounded,
                    label: 'Table view',
                    onTap: () => setState(() => _isCardView = false),
                    padding: chipPadding,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _toggleChip({
    required bool selected,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    EdgeInsets? padding,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryColor.withOpacity(0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: selected
                  ? AppColors.primaryColor
                  : const Color(0xFF9E9E9E),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected
                    ? AppColors.primaryColor
                    : const Color(0xFF9E9E9E),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsCards(AddProductProvider provider) {
    final List<Widget> cards = [];
    for (int i = 0; i < provider.productCount; i++) {
      final entry = provider.products.length > i ? provider.products[i] : null;
      cards.add(
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE0E0E0)),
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Product ${i + 1}',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (provider.productCount > 1)
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => provider.removeProductEntry(i),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              // Category field
              _outlinedDropdownCategory(provider, i, entry, isRequired: true),
              const SizedBox(height: 12),
              if (entry?.isOtherCategorySelected == true) ...[
                _buildCustomCategoryField(provider, i, entry),
                const SizedBox(height: 12),
              ],
              // Images field with validation
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Product Images',
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: (entry?.isImageValid ?? true)
                              ? const Color(0xFF424242)
                              : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '*',
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const Spacer(),
                      // Show image limit info
                      if (!provider.isUnlimitedImages &&
                          provider.imageLimit > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${(entry?.images.length ?? 0)}/${provider.imageLimit}',
                            style: TextStyle(
                              fontFamily: AppFonts.fontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        )
                      else if (provider.isUnlimitedImages)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Unlimited',
                            style: TextStyle(
                              fontFamily: AppFonts.fontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _imagesCell(provider, i, entry, expanded: true),
                ],
              ),
              const SizedBox(height: 12),
              // Product Name
              _outlinedField(
                entry?.nameController,
                'Product Name',
                Icons.inventory_2_outlined,
                isRequired: true,
                isValid: entry?.isNameValid ?? true,
              ),
              const SizedBox(height: 12),
              // Brand Name (Dropdown)
              _outlinedDropdownBrand(provider, i, entry),
              const SizedBox(height: 12),
              if (entry?.isOtherBrandSelected == true) ...[
                _buildCustomBrandField(provider, i, entry),
                const SizedBox(height: 12),
              ],
              // Spec
              _outlinedMultiline(
                entry?.specController,
                'Specification description',
                isRequired: true,
                isValid: entry?.isSpecValid ?? true,
                productEntry: entry,
                fieldName: 'specification',
              ),
              const SizedBox(height: 12),
              // Description
              _outlinedMultiline(
                entry?.descriptionController,
                'Product description',
                isRequired: true,
                isValid: entry?.isDescriptionValid ?? true,
                productEntry: entry,
                fieldName: 'description',
              ),
              const SizedBox(height: 12),
              // Price per product
              _outlinedField(
                entry?.priceController,
                'Price per product',
                AppConstants.currency,
                keyboardType: TextInputType.number,
                isRequired: true,
                isValid: entry?.isPriceValid ?? true,
              ),
              const SizedBox(height: 8),
              // Price display checkbox
              _buildPriceDisplayCheckbox(provider, i, entry),
              const SizedBox(height: 12),
              // Minimum Order Quantity
              _outlinedField(
                entry?.minOrderQtyController,
                'Minimum Order Quantity',
                Icons.confirmation_number_outlined,
                keyboardType: TextInputType.number,
                isRequired: true,
                isValid: entry?.isMinOrderValid ?? true,
              ),
              const SizedBox(height: 12),
              // Available Quantity
              _outlinedField(
                entry?.availableQtyController,
                'Available Quantity',
                Icons.inventory_outlined,
                keyboardType: TextInputType.number,
                isRequired: true,
                isValid: entry?.isQuantityValid ?? true,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      );
    }

    // Add "Add More Product" button
    if (provider.productCount < 10) {
      cards.add(_buildAddMoreProductButton(provider));
    }

    return Column(children: cards);
  }

  Widget _outlinedField(
    TextEditingController? controller,
    String hint,
    dynamic prefix, { // Can be IconData or String
    TextInputType? keyboardType,
    bool isRequired = false,
    bool isValid = true,
  }) {
    Widget prefixWidget;

    if (prefix is IconData) {
      prefixWidget = Icon(prefix, color: AppColors.primaryColor);
    } else if (prefix is String) {
      prefixWidget = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12),
        child: Text(
          prefix,
          style: TextStyle(
            color: AppColors.primaryColor,
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
      );
    } else {
      prefixWidget = const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isRequired)
          Row(
            children: [
              Text(
                hint,
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isValid ? const Color(0xFF424242) : Colors.red,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '*',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        if (isRequired) const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixWidget,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isValid ? const Color(0xFFE0E0E0) : Colors.red,
                width: isValid ? 1.0 : 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isValid ? AppColors.primaryColor : Colors.red,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
          ),
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            color: const Color(0xFF212121),
          ),
        ),
      ],
    );
  }

  Widget _outlinedMultiline(
    TextEditingController? controller,
    String hint, {
    bool isRequired = false,
    bool isValid = true,
    ProductEntry? productEntry,
    String? fieldName,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isRequired)
          Row(
            children: [
              Text(
                hint,
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isValid ? const Color(0xFF424242) : Colors.red,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '*',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        if (isRequired) const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            hintText:
                (productEntry != null &&
                    productEntry.isListening &&
                    productEntry.currentField == fieldName)
                ? 'Listening... ${productEntry.lastWords}'
                : hint,
            alignLabelWithHint: true,
            filled: true,
            fillColor:
                (productEntry != null &&
                    productEntry.isListening &&
                    productEntry.currentField == fieldName)
                ? Colors.red.withOpacity(0.05)
                : Colors.white,
            contentPadding: const EdgeInsets.all(12),
            suffixIcon: (productEntry != null && fieldName != null)
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Speech to text button
                      Container(
                        decoration: BoxDecoration(
                          color:
                              (productEntry.isListening &&
                                  productEntry.currentField == fieldName)
                              ? Colors.red.withOpacity(0.1)
                              : AppColors.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: IconButton(
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              (productEntry.isListening &&
                                      productEntry.currentField == fieldName)
                                  ? Icons.mic
                                  : Icons.mic_none,
                              key: ValueKey(
                                productEntry.isListening &&
                                    productEntry.currentField == fieldName,
                              ),
                              color:
                                  (productEntry.isListening &&
                                      productEntry.currentField == fieldName)
                                  ? Colors.red
                                  : AppColors.primaryColor,
                              size: 20,
                            ),
                          ),
                          onPressed: () async {
                            if (productEntry.speechAvailable) {
                              productEntry.toggleListening(fieldName);
                            } else {
                              // Show a message or try to initialize speech again
                              print(
                                'Speech not available. Trying to initialize...',
                              );
                              await productEntry.initSpeech();
                              // Show a snackbar to inform user
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Initializing speech recognition...',
                                  ),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                          tooltip: productEntry.speechAvailable
                              ? ((productEntry.isListening &&
                                        productEntry.currentField == fieldName)
                                    ? 'Stop listening'
                                    : 'Start voice input')
                              : 'Speech not available',
                          padding: const EdgeInsets.all(6),
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                        ),
                      ),
                    ],
                  )
                : null,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isValid ? const Color(0xFFE0E0E0) : Colors.red,
                width: isValid ? 1.0 : 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isValid ? AppColors.primaryColor : Colors.red,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
          ),
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            color: const Color(0xFF212121),
          ),
        ),
      ],
    );
  }

  Widget _outlinedDropdownCategory(
    AddProductProvider provider,
    int rowIndex,
    ProductEntry? entry, {
    bool isRequired = false,
  }) {
    final categories = provider.availableCategories;
    final current = entry?.selectedCategory;
    if (provider.isLoadingCategories) {
      return InputDecorator(
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primaryColor, width: 1.5),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryColor,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Loading categories...',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                color: const Color(0xFF9E9E9E),
              ),
            ),
          ],
        ),
      );
    }
    // If no categories fetched yet, show retry chip to fetch
    if (categories.isEmpty) {
      return InputDecorator(
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primaryColor, width: 1.5),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, size: 16, color: Color(0xFF9E9E9E)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'No categories. Tap to retry.',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  color: const Color(0xFF9E9E9E),
                ),
              ),
            ),
            TextButton(
              onPressed: () => provider.loadCategories(context),
              child: Text(
                'Retry',
                style: TextStyle(color: AppColors.primaryColor),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isRequired)
          Row(
            children: [
              Text(
                'Category',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: (entry?.isCategoryValid ?? true)
                      ? const Color(0xFF424242)
                      : Colors.red,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '*',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        if (isRequired) const SizedBox(height: 8),
        InputDecorator(
          decoration: InputDecoration(
            prefixIcon: Icon(
              Icons.category_outlined,
              color: AppColors.primaryColor,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: (entry?.isCategoryValid ?? true)
                    ? const Color(0xFFE0E0E0)
                    : Colors.red,
                width: (entry?.isCategoryValid ?? true) ? 1.0 : 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: (entry?.isCategoryValid ?? true)
                    ? AppColors.primaryColor
                    : Colors.red,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: current != null && categories.contains(current)
                  ? current
                  : null,
              hint: Text(
                'Select Category',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  color: const Color(0xFF9E9E9E),
                ),
              ),
              items: categories
                  .map(
                    (c) => DropdownMenuItem<String>(
                      value: c,
                      child: Text(
                        c,
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 14,
                          color: const Color(0xFF212121),
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val == null) return;
                provider.setProductCategory(rowIndex, val);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _outlinedDropdownBrand(
    AddProductProvider provider,
    int rowIndex,
    ProductEntry? entry,
  ) {
    final List<Brand> brands = provider.availableBrands;
    final Brand? selected =
        (entry?.brandId != null && entry!.brandId!.isNotEmpty)
        ? brands.firstWhere(
            (b) => b.id.toString() == entry.brandId,
            orElse: () => brands.isNotEmpty
                ? brands.first
                : Brand(id: '0', name: 'Other'),
          )
        : null;
    return InputDecorator(
      decoration: InputDecoration(
        prefixIcon: Icon(
          Icons.business_outlined,
          color: AppColors.primaryColor,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primaryColor, width: 1.5),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Brand>(
          isExpanded: true,
          value: (selected != null && brands.any((b) => b.id == selected.id))
              ? selected
              : null,
          hint: Text(
            'Select Brand',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 14,
              color: const Color(0xFF9E9E9E),
            ),
          ),
          items: brands
              .map(
                (b) => DropdownMenuItem<Brand>(
                  value: b,
                  child: Text(
                    b.name,
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 14,
                      color: const Color(0xFF212121),
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: (val) {
            if (val == null) return;
            entry?.brandController.text = val.name;
            entry?.brandId = val.id.toString();
            setState(() {});
          },
        ),
      ),
    );
  }

  Widget _tableCategoryDropdown(
    AddProductProvider provider,
    int rowIndex,
    ProductEntry? entry,
  ) {
    final categories = provider.availableCategories;
    final current = entry?.selectedCategory;
    if (provider.isLoadingCategories) {
      return SizedBox(
        width: 160,
        child: Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 6),
            const Text('Loading...'),
          ],
        ),
      );
    }
    if (categories.isEmpty) {
      return SizedBox(
        width: 160,
        child: Row(
          children: [
            const Icon(Icons.info_outline, size: 14, color: Color(0xFF9E9E9E)),
            const SizedBox(width: 6),
            const Text('No categories'),
            const SizedBox(width: 6),
            TextButton(
              onPressed: () => provider.loadCategories(context),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      width: 160,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: current != null && categories.contains(current)
              ? current
              : null,
          hint: const Text('Category'),
          items: categories
              .map((c) => DropdownMenuItem<String>(value: c, child: Text(c)))
              .toList(),
          onChanged: (val) {
            if (val == null) return;
            provider.setProductCategory(rowIndex, val);
          },
        ),
      ),
    );
  }

  Widget _tableDropdownBrand(
    AddProductProvider provider,
    int rowIndex,
    ProductEntry? entry,
  ) {
    final List<Brand> brands = provider.availableBrands;
    final Brand? selected =
        (entry?.brandId != null && entry!.brandId!.isNotEmpty)
        ? brands.firstWhere(
            (b) => b.id.toString() == entry.brandId,
            orElse: () => brands.isNotEmpty
                ? brands.first
                : Brand(id: '0', name: 'Other'),
          )
        : null;
    return SizedBox(
      width: 160,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Brand>(
          isExpanded: true,
          value: (selected != null && brands.any((b) => b.id == selected.id))
              ? selected
              : null,
          hint: const Text('Brand'),
          items: brands
              .map(
                (b) => DropdownMenuItem<Brand>(value: b, child: Text(b.name)),
              )
              .toList(),
          onChanged: (val) {
            if (val == null) return;
            entry?.brandController.text = val.name;
            entry?.brandId = val.id.toString();
            setState(() {});
          },
        ),
      ),
    );
  }

  Widget _tableTextField(
    TextEditingController? controller,
    String hint, {
    TextInputType? keyboardType,
    bool isValid = true,
    ProductEntry? productEntry,
    String? fieldName,
  }) {
    return SizedBox(
      width: 140,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          isDense: true,
          hintText:
              (productEntry != null &&
                  productEntry.isListening &&
                  productEntry.currentField == fieldName)
              ? 'Listening... ${productEntry.lastWords}'
              : hint,
          filled:
              (productEntry != null &&
              productEntry.isListening &&
              productEntry.currentField == fieldName),
          fillColor:
              (productEntry != null &&
                  productEntry.isListening &&
                  productEntry.currentField == fieldName)
              ? Colors.red.withOpacity(0.05)
              : null,
          suffixIcon: (productEntry != null && fieldName != null)
              ? Container(
                  decoration: BoxDecoration(
                    color:
                        (productEntry.isListening &&
                            productEntry.currentField == fieldName)
                        ? Colors.red.withOpacity(0.1)
                        : AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: IconButton(
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        (productEntry.isListening &&
                                productEntry.currentField == fieldName)
                            ? Icons.mic
                            : Icons.mic_none,
                        key: ValueKey(
                          productEntry.isListening &&
                              productEntry.currentField == fieldName,
                        ),
                        color:
                            (productEntry.isListening &&
                                productEntry.currentField == fieldName)
                            ? Colors.red
                            : AppColors.primaryColor,
                        size: 16,
                      ),
                    ),
                    onPressed: () async {
                      if (productEntry.speechAvailable) {
                        productEntry.toggleListening(fieldName);
                      } else {
                        print('Speech not available. Trying to initialize...');
                        await productEntry.initSpeech();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Initializing speech recognition...'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    tooltip: productEntry.speechAvailable
                        ? ((productEntry.isListening &&
                                  productEntry.currentField == fieldName)
                              ? 'Stop listening'
                              : 'Start voice input')
                        : 'Speech not available',
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                  ),
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: isValid ? const Color(0xFFE0E0E0) : Colors.red,
              width: isValid ? 1.0 : 1.5,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: isValid ? const Color(0xFFE0E0E0) : Colors.red,
              width: isValid ? 1.0 : 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: isValid ? AppColors.primaryColor : Colors.red,
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
        ),
      ),
    );
  }

  Widget _tableMultilineField(
    TextEditingController? controller,
    String hint, {
    bool isValid = true,
    ProductEntry? productEntry,
    String? fieldName,
  }) {
    return SizedBox(
      width: 200,
      height: 80, // Fixed height to prevent overflow
      child: TextFormField(
        controller: controller,
        maxLines: 3,
        textAlignVertical: TextAlignVertical.top,
        decoration: InputDecoration(
          isDense: true,
          hintText:
              (productEntry != null &&
                  productEntry.isListening &&
                  productEntry.currentField == fieldName)
              ? 'Listening... ${productEntry.lastWords}'
              : hint,
          filled:
              (productEntry != null &&
              productEntry.isListening &&
              productEntry.currentField == fieldName),
          fillColor:
              (productEntry != null &&
                  productEntry.isListening &&
                  productEntry.currentField == fieldName)
              ? Colors.red.withOpacity(0.05)
              : null,
          suffixIcon: (productEntry != null && fieldName != null)
              ? Container(
                  decoration: BoxDecoration(
                    color:
                        (productEntry.isListening &&
                            productEntry.currentField == fieldName)
                        ? Colors.red.withOpacity(0.1)
                        : AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: IconButton(
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        (productEntry.isListening &&
                                productEntry.currentField == fieldName)
                            ? Icons.mic
                            : Icons.mic_none,
                        key: ValueKey(
                          productEntry.isListening &&
                              productEntry.currentField == fieldName,
                        ),
                        color:
                            (productEntry.isListening &&
                                productEntry.currentField == fieldName)
                            ? Colors.red
                            : AppColors.primaryColor,
                        size: 16,
                      ),
                    ),
                    onPressed: () async {
                      if (productEntry.speechAvailable) {
                        productEntry.toggleListening(fieldName);
                      } else {
                        print('Speech not available. Trying to initialize...');
                        await productEntry.initSpeech();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Initializing speech recognition...'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    tooltip: productEntry.speechAvailable
                        ? ((productEntry.isListening &&
                                  productEntry.currentField == fieldName)
                              ? 'Stop listening'
                              : 'Start voice input')
                        : 'Speech not available',
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                  ),
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: isValid ? const Color(0xFFE0E0E0) : Colors.red,
              width: isValid ? 1.0 : 1.5,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: isValid ? const Color(0xFFE0E0E0) : Colors.red,
              width: isValid ? 1.0 : 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: isValid ? AppColors.primaryColor : Colors.red,
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
        ),
      ),
    );
  }

  Widget _tableCustomCategoryField(
    AddProductProvider provider,
    int rowIndex,
    ProductEntry? entry,
  ) {
    return SizedBox(
      width: 140,
      child: TextFormField(
        initialValue: entry?.customCategory ?? '',
        onChanged: (value) {
          provider.setProductCustomCategory(rowIndex, value);
        },
        decoration: InputDecoration(
          isDense: true,
          hintText: 'Custom Category',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
        ),
      ),
    );
  }

  Widget _tableCustomBrandField(
    AddProductProvider provider,
    int rowIndex,
    ProductEntry? entry,
  ) {
    return SizedBox(
      width: 140,
      child: TextFormField(
        initialValue: entry?.customBrand ?? '',
        onChanged: (value) {
          provider.setProductCustomBrand(rowIndex, value);
        },
        decoration: InputDecoration(
          isDense: true,
          hintText: 'Custom Brand',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
        ),
      ),
    );
  }

  Widget _imagesCell(
    AddProductProvider provider,
    int rowIndex,
    ProductEntry? entry, {
    bool expanded = false,
  }) {
    final images = entry?.images ?? [];
    final bool canAddMoreImages =
        provider.isUnlimitedImages || images.length < provider.imageLimit;

    return SizedBox(
      width: expanded ? double.infinity : 220,
      child: Row(
        children: [
          GestureDetector(
            onTap: canAddMoreImages
                ? () => _pickImageForRow(provider, rowIndex)
                : null,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: canAddMoreImages
                    ? AppColors.primaryColor.withOpacity(0.08)
                    : Colors.grey.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: canAddMoreImages
                      ? (entry?.isImageValid ?? true)
                            ? AppColors.primaryColor.withOpacity(0.2)
                            : Colors.red
                      : Colors.grey.withOpacity(0.3),
                  width: (entry?.isImageValid ?? true) ? 1.0 : 2.0,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    canAddMoreImages ? Icons.add_a_photo_rounded : Icons.block,
                    color: canAddMoreImages
                        ? AppColors.primaryColor
                        : Colors.grey,
                    size: 20,
                  ),
                  if (!provider.isUnlimitedImages &&
                      provider.imageLimit > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${images.length}/${provider.imageLimit}',
                      style: TextStyle(
                        fontSize: 10,
                        color: canAddMoreImages
                            ? AppColors.primaryColor
                            : Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int i = 0; i < images.length; i++)
                    GestureDetector(
                      onTap: () => provider.setMainImageForRow(rowIndex, i),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: i == 0
                                    ? AppColors.primaryColor
                                    : Colors.grey[300]!,
                                width: i == 0 ? 2 : 1,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.file(images[i], fit: BoxFit.cover),
                            ),
                          ),
                          Positioned(
                            right: 2,
                            top: -5,
                            child: GestureDetector(
                              onTap: () => provider.removeProductImageForRow(
                                rowIndex,
                                i,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImageForRow(
    AddProductProvider provider,
    int rowIndex,
  ) async {
    try {
      final File? selectedImage = await context.showImageSourceDialog();
      if (selectedImage != null) {
        provider.addProductImageForRow(rowIndex, selectedImage);
      }
    } catch (_) {}
  }

  Widget _buildDraftManagementButtons(AddProductProvider addProductProvider) {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            text: 'Load Drafts',
            type: AppButtonType.outline,
            size: AppButtonSize.medium,
            onPressed: () => _showDraftList(addProductProvider),
            icon: Icons.folder_open,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(AddProductProvider addProductProvider) {
    return Row(
      children: [
        // Save Draft Button
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              gradient: addProductProvider.isDraftLoading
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
                onTap: addProductProvider.isDraftLoading
                    ? null
                    : () async {
                        final success = await addProductProvider.saveDraft(
                          context,
                        );
                        if (success && mounted) {
                          _showDraftSavedPopup(context);
                        }
                      },
                borderRadius: BorderRadius.circular(16),
                child: Center(
                  child: addProductProvider.isDraftLoading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            ),
                            Text(
                              'Saving Draft...',
                              style: TextStyle(
                                fontFamily: AppFonts.fontFamily,
                                fontSize: 12,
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
                              Icons.save_outlined,
                              color: Colors.white,
                              size: 16,
                            ),
                            Text(
                              'Save Draft',
                              style: TextStyle(
                                fontFamily: AppFonts.fontFamily,
                                fontSize: 12,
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
        ),
        const SizedBox(width: 16),
        // Post/Publish Button
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              gradient: addProductProvider.isPostLoading
                  ? LinearGradient(
                      colors: [
                        const Color(0xFFE53E3E).withOpacity(0.6),
                        const Color(0xFFE53E3E).withOpacity(0.4),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : const LinearGradient(
                      colors: [Color(0xFFE53E3E), Color(0xFFC53030)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE53E3E).withOpacity(0.3),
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
                onTap: addProductProvider.isPostLoading
                    ? null
                    : () async {
                        final success = await addProductProvider.addProduct(
                          context,
                        );
                        if (success && mounted) {
                          _showSuccessPopup(context);
                        }
                      },
                borderRadius: BorderRadius.circular(16),
                child: Center(
                  child: addProductProvider.isPostLoading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Publishing...',
                              style: TextStyle(
                                fontFamily: AppFonts.fontFamily,
                                fontSize: 12,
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
                              Icons.rocket_launch_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            Text(
                              'Post/Publish',
                              style: TextStyle(
                                fontFamily: AppFonts.fontFamily,
                                fontSize: 12,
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
        ),
      ],
    );
  }

  Widget _buildSuccessMessage(String successMessage) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF4CAF50).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF4CAF50).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            color: const Color(0xFF4CAF50),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              successMessage,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF4CAF50),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomCategoryField(
    AddProductProvider provider,
    int productIndex,
    ProductEntry? entry,
  ) {
    return TextFormField(
      initialValue: entry?.customCategory ?? '',
      onChanged: (value) {
        provider.setProductCustomCategory(productIndex, value);
      },
      decoration: InputDecoration(
        hintText: 'Enter custom category name...',

        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      style: TextStyle(
        fontFamily: AppFonts.fontFamily,
        fontSize: 14,
        color: const Color(0xFF212121),
      ),
    );
  }

  Widget _buildCustomBrandField(
    AddProductProvider provider,
    int productIndex,
    ProductEntry? entry,
  ) {
    return TextFormField(
      initialValue: entry?.customBrand ?? '',
      onChanged: (value) {
        provider.setProductCustomBrand(productIndex, value);
      },
      decoration: InputDecoration(
        hintText: 'Enter custom brand name...',

        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),

      style: TextStyle(
        fontFamily: AppFonts.fontFamily,
        fontSize: 14,
        color: const Color(0xFF212121),
      ),
    );
  }

  Widget _buildAddMoreProductButton(AddProductProvider provider) {
    return Container(
      width: MediaQuery.of(context).size.width * 90 / 100,
      margin: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () => provider.addProductEntry(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primaryColor.withOpacity(0.08),
                AppColors.primaryColor.withOpacity(0.04),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.primaryColor.withOpacity(0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryColor.withOpacity(0.08),
                blurRadius: 12,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Icon container
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryColor,
                      AppColors.primaryColor.withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.3),
                      blurRadius: 8,
                      spreadRadius: 0,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(Icons.add_rounded, color: Colors.white, size: 20),
              ),

              // Text content
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Add More Product',
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tap to add another product',
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 10,
                      color: const Color(0xFF757575),
                    ),
                  ),
                ],
              ),

              // Arrow indicator
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.primaryColor,
                  size: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceDisplayCheckbox(
    AddProductProvider provider,
    int productIndex,
    ProductEntry? entry,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: entry?.showPriceOnDetails ?? true,
            onChanged: (value) {
              provider.toggleProductPriceDisplay(productIndex);
            },
            activeColor: AppColors.primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Show price on product details',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF424242),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tablePriceDisplayCheckbox(
    AddProductProvider provider,
    int productIndex,
    ProductEntry? entry,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Checkbox(
          value: entry?.showPriceOnDetails ?? true,
          onChanged: (value) {
            provider.toggleProductPriceDisplay(productIndex);
          },
          activeColor: AppColors.primaryColor,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
        const SizedBox(width: 4),
        Text(
          'Show price',
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 11,
            color: const Color(0xFF424242),
          ),
        ),
      ],
    );
  }

  void _showSuccessPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 0,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success Animation
                SizedBox(
                  width: 200,
                  height: 200,
                  child: Lottie.asset(
                    'lib/assets/icons/Success.json',
                    fit: BoxFit.cover,
                    repeat: false,
                  ),
                ),
                Text(
                  'Success!',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(height: 12),

                // Success Message
                Text(
                  'Your Product is submitted for review.\nIt will be published post approved by Admin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 16,
                    color: const Color(0xFF424242),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                // OK Button
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryColor,
                        AppColors.primaryColor.withOpacity(0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 0,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                        // Navigate to home screen
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRoutes.home,
                          (route) => false,
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Center(
                        child: Text(
                          'OK',
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDraftSavedPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 0,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Draft Saved Icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(60),
                  ),
                  child: Icon(
                    Icons.save_outlined,
                    size: 60,
                    color: AppColors.primaryColor,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Draft Saved!',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor,
                  ),
                ),
                const SizedBox(height: 12),

                // Draft Message
                Text(
                  'Your product draft has been saved successfully.\nYou can continue editing or publish it later.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 16,
                    color: const Color(0xFF424242),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                // OK Button
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryColor,
                        AppColors.primaryColor.withOpacity(0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 0,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                        // Stay on the same screen to continue editing
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Center(
                        child: Text(
                          'Continue Editing',
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDraftList(AddProductProvider addProductProvider) async {
    final drafts = await addProductProvider.getAllDrafts();

    if (drafts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No saved drafts found',
            style: TextStyle(fontFamily: AppFonts.fontFamily),
          ),
          backgroundColor: AppColors.primaryColor,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Saved Drafts',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textColor,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 300,
                  child: ListView.builder(
                    itemCount: drafts.length,
                    itemBuilder: (context, index) {
                      final draft = drafts[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primaryColor.withOpacity(0.2),
                          ),
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.description,
                              color: AppColors.primaryColor,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            draft.name,
                            style: TextStyle(
                              fontFamily: AppFonts.fontFamily,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textColor,
                            ),
                          ),
                          subtitle: Text(
                            'Saved: ${_formatDate(draft.savedAt)}',
                            style: TextStyle(
                              fontFamily: AppFonts.fontFamily,
                              fontSize: 12,
                              color: AppColors.textColor.withOpacity(0.6),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: AppColors.primaryColor,
                                  size: 20,
                                ),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  _loadDraft(addProductProvider, draft.id);
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                onPressed: () {
                                  _deleteDraft(addProductProvider, draft.id);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: 'Close',
                        type: AppButtonType.outline,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        text: 'Clear All',
                        type: AppButtonType.error,
                        onPressed: () {
                          Navigator.of(context).pop();
                          _clearAllDrafts(addProductProvider);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _loadDraft(AddProductProvider addProductProvider, String draftId) async {
    final success = await addProductProvider.loadDraftById(draftId);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Draft loaded successfully',
            style: TextStyle(fontFamily: AppFonts.fontFamily),
          ),
          backgroundColor: AppColors.primaryColor,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to load draft',
            style: TextStyle(fontFamily: AppFonts.fontFamily),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _deleteDraft(
    AddProductProvider addProductProvider,
    String draftId,
  ) async {
    final success = await addProductProvider.deleteDraft(draftId);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Draft deleted successfully',
            style: TextStyle(fontFamily: AppFonts.fontFamily),
          ),
          backgroundColor: AppColors.primaryColor,
        ),
      );
      // Refresh the draft list
      _showDraftList(addProductProvider);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to delete draft',
            style: TextStyle(fontFamily: AppFonts.fontFamily),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _clearAllDrafts(AddProductProvider addProductProvider) async {
    final success = await addProductProvider.clearAllDrafts();
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'All drafts cleared successfully',
            style: TextStyle(fontFamily: AppFonts.fontFamily),
          ),
          backgroundColor: AppColors.primaryColor,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to clear drafts',
            style: TextStyle(fontFamily: AppFonts.fontFamily),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _getRouteForIndex(int index) {
    switch (index) {
      case 0:
        return AppRoutes.home;
      case 1:
        return AppRoutes.category;
      case 2:
        return AppRoutes.addProduct;
      case 3:
        return AppRoutes.profile;
      default:
        return AppRoutes.home;
    }
  }
}
