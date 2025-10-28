import 'dart:convert';

import 'package:TechXChange/app/utilities/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:photo_view/photo_view.dart';
import '../../providers/product_details_provider.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_constants.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_languages.dart';
import '../../utilities/app_api_url.dart';
import '../../utilities/app_Images.dart';
import '../../utilities/app_localstorage.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late PageController _imagePageController;
  int _currentImageIndex = 0;
  bool _showOwnerDetails = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _imagePageController = PageController();

    // Fetch product details when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchProductDetails();
    });
  }

  Future<void> _fetchProductDetails() async {
    setState(() {
      _isLoading = true;
    });

    final productProvider = Provider.of<ProductDetailsProvider>(
      context,
      listen: false,
    );
    dynamic rawProductId = widget.product['product_id'] ?? widget.product['id'];
    int? productId;
    if (rawProductId is int) {
      productId = rawProductId;
    } else if (rawProductId is String) {
      productId = int.tryParse(rawProductId);
    }

    print('🔄 Fetching product details for ID: $productId');

    if (productId != null && productId > 0) {
      final String raw = await AppLocalStorage.getUserData();
      final dynamic userData = raw.isNotEmpty ? jsonDecode(raw) : {};
      final int userId = userData['userDataArray']?['user_id'] ?? 0;
      productProvider
          .fetchProductDetails(userId: userId, productId: productId)
          .then((_) {
            setState(() {
              _isLoading = false;
            });
          })
          .catchError((error) {
            setState(() {
              _isLoading = false;
            });
            print('❌ Error fetching product details: $error');
          });
    } else {
      setState(() {
        _isLoading = false;
      });
      print('❌ Invalid product ID');
    }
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
    _imagePageController.dispose();
    super.dispose();
  }

  // Function to make a phone call
  // Function to make a phone call with proper error handling
  Future<void> _makePhoneCall(String phoneNumber) async {
    try {
      // Validate and clean the phone number
      String cleanedNumber = _cleanPhoneNumber(phoneNumber);

      if (cleanedNumber.isEmpty) {
        _showErrorSnackbar('Invalid phone number');
        return;
      }

      // Create the tel URI with proper formatting. Some OEMs require `tel://`.
      final Uri launchUri = Uri.parse('tel:$cleanedNumber');

      // Check if the device can handle tel: URLs
      bool canLaunch = await canLaunchUrl(launchUri);

      if (canLaunch) {
        // Use external application to force dialer. Fallback to in-app if needed.
        final bool launched = await launchUrl(
          launchUri,
          mode: LaunchMode.externalApplication,
        );
        if (!launched) {
          await launchUrl(launchUri, mode: LaunchMode.platformDefault);
        }
      } else {
        _showErrorSnackbar('Cannot make phone calls on this device');
      }
    } catch (e) {
      print('❌ Phone call error: $e');
      _showErrorSnackbar('Failed to initiate phone call: ${e.toString()}');
    }
  }

  // Function to clean and validate phone number
  String _cleanPhoneNumber(String phoneNumber) {
    if (phoneNumber.isEmpty) return '';

    // Remove all non-digit characters except +
    String cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    // Remove spaces, hyphens, parentheses, etc.
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), '');
    cleaned = cleaned.replaceAll('-', '');
    cleaned = cleaned.replaceAll('(', '');
    cleaned = cleaned.replaceAll(')', '');
    cleaned = cleaned.replaceAll('.', '');

    // Validate the number
    if (cleaned.isEmpty) return '';

    // Check if it starts with + (international format) or add country code if needed
    if (!cleaned.startsWith('+')) {
      // You might want to add a default country code here
      // For example, if you know your users are primarily in a specific country
      // cleaned = '+1$cleaned'; // US/Canada
      // cleaned = '+91$cleaned'; // India
      // etc.
    }

    return cleaned;
  }

  // Helper function to show error messages
  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Function to show full-screen image viewer with zoom
  void _showFullScreenImage(List<String> images, int initialIndex) {
    print("Images : $images");
    print("Initial Index : $initialIndex");
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            FullScreenImageViewer(images: images, initialIndex: initialIndex),
      ),
    );
  }

  // Function to send SMS
  // Function to send SMS with improved error handling
  Future<void> _sendSMS(String phoneNumber) async {
    try {
      String cleanedNumber = _cleanPhoneNumber(phoneNumber);

      if (cleanedNumber.isEmpty) {
        _showErrorSnackbar('Invalid phone number for SMS');
        return;
      }

      final Uri launchUri = Uri.parse('sms:$cleanedNumber');

      if (await canLaunchUrl(launchUri)) {
        final bool launched = await launchUrl(
          launchUri,
          mode: LaunchMode.externalApplication,
        );
        if (!launched) {
          await launchUrl(launchUri, mode: LaunchMode.platformDefault);
        }
      } else {
        _showErrorSnackbar('Cannot send SMS on this device');
      }
    } catch (e) {
      print('❌ SMS error: $e');
      _showErrorSnackbar('Failed to open messaging app: ${e.toString()}');
    }
  }

  // Function to send email
  Future<void> _sendEmail(String email) async {
    final Uri launchUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not launch email'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Extract owner details from product data with better phone handling
  Map<String, dynamic> _getOwnerDetails(
    ProductDetailsProvider productProvider,
  ) {
    final productData = productProvider.productDetails ?? widget.product;

    String businessName =
        (productData['business_name'] ??
                productData['owner_business_name'] ??
                productData['seller_business_name'] ??
                productData['contact_business_name'] ??
                '')
            .toString();

    String ownerName =
        (productData['username'] ??
                productData['owner_name'] ??
                productData['seller_name'] ??
                'Unknown Owner')
            .toString();

    String ownerPhone =
        (productData['mobile'] ??
                productData['owner_moble'] ??
                productData['phone'] ??
                '')
            .toString()
            .trim();

    // Clean the number for cross-device compatibility
    final String cleanedPhone = _cleanPhoneNumber(ownerPhone);

    String ownerEmail =
        (productData['email'] ??
                productData['owner_email'] ??
                productData['seller_email'] ??
                productData['contact_email'] ??
                '')
            .toString();

    String ownerLocation =
        (productData['business_location'] ??
                productData['seller_location'] ??
                productData['location'] ??
                productData['city'] ??
                productData['address'] ??
                'Unknown Location')
            .toString();

    bool isVerified =
        (productData['is_verified'] ??
                productData['seller_verified'] ??
                productData['verified'] ??
                false)
            as bool;

    return {
      'name': ownerName,
      'businessName': businessName,
      'phone': cleanedPhone,
      'email': ownerEmail,
      'location': ownerLocation,
      'isVerified': isVerified.toString(),
      'hasValidPhone': cleanedPhone.isNotEmpty,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Consumer<ProductDetailsProvider>(
        builder: (context, productProvider, child) {
          if (_isLoading) {
            return _buildShimmerLoadingScreen();
          }

          return AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: CustomScrollView(
                    slivers: [
                      _buildSliverAppBar(productProvider),
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            const SizedBox(height: 20),
                            _buildProductImages(productProvider),
                            const SizedBox(height: 20),
                            _buildProductInfo(productProvider),
                            const SizedBox(height: 20),
                            _buildProductStockInfo(productProvider),
                            const SizedBox(height: 20),
                            _buildProductDescription(productProvider),
                            const SizedBox(height: 20),
                            _buildProductSpecifications(productProvider),
                            const SizedBox(height: 20),
                            _buildOwnerSection(productProvider),
                            const SizedBox(height: 25),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildShimmerLoadingScreen() {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primaryColor, AppColors.secondaryColor],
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
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Shimmer.fromColors(
          baseColor: Colors.white.withOpacity(0.5),
          highlightColor: Colors.white,
          child: Container(width: 150, height: 20, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Shimmer for product images
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  height: 300,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Shimmer for product info
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 24,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 8),
                    Container(width: 120, height: 16, color: Colors.white),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(width: 100, height: 28, color: Colors.white),
                        const Spacer(),
                        Container(width: 30, height: 30, color: Colors.white),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Shimmer for description
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(width: 120, height: 18, color: Colors.white),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      height: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      height: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 8),
                    Container(width: 200, height: 14, color: Colors.white),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Shimmer for specifications
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(width: 140, height: 18, color: Colors.white),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(width: 60, height: 14, color: Colors.white),
                        const Spacer(),
                        Container(width: 100, height: 14, color: Colors.white),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(width: 80, height: 14, color: Colors.white),
                        const Spacer(),
                        Container(width: 150, height: 14, color: Colors.white),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Shimmer for owner section button
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOwnerSection(ProductDetailsProvider productProvider) {
    // If owner details are already shown, display them
    if (_showOwnerDetails) {
      return _buildProductOwnerDetails(productProvider);
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      width: MediaQuery.of(context).size.width * 90 / 100,
      padding: const EdgeInsets.all(16),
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
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          onPressed: productProvider.isLoadingOwnerDetails
              ? null
              : () async {
                  setState(() {
                    _showOwnerDetails = true;
                  });

                  final productData =
                      productProvider.productDetails ?? widget.product;
                  final String otherUserId = (productData['user_id'] ?? '')
                      .toString();
                  final String raw = await AppLocalStorage.getUserData();
                  final dynamic userData = raw.isNotEmpty
                      ? jsonDecode(raw)
                      : {};
                  final int ourUserId =
                      userData['userDataArray']?['user_id'] ?? 0;

                  if (otherUserId.isNotEmpty &&
                      ourUserId.toString().isNotEmpty) {
                    try {
                      await productProvider.viewUserDetails(
                        otherUserId,
                        ourUserId.toString(),
                      );
                    } catch (e) {
                      // Handle error (show snackbar, etc.)
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to load owner details'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      // Optionally hide the owner details section on error
                      // setState(() { _showOwnerDetails = false; });
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Owner information not available'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                },
          icon: productProvider.isLoadingOwnerDetails
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Icon(Icons.person_search_rounded, color: Colors.white),
          label: productProvider.isLoadingOwnerDetails
              ? Text(
                  'Loading...',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                )
              : Text(
                  'Show Product Owner Details',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(ProductDetailsProvider productProvider) {
    // Display original product name from widget.product while loading or if provider data is not available
    String productName = 'Product';
    if (productProvider.productDetails != null) {
      productName = productProvider.productName;
    } else if (widget.product['product_name'] != null &&
        widget.product['product_name'].toString().trim().isNotEmpty) {
      productName = widget.product['product_name'].toString();
    } else if (widget.product['name'] != null &&
        widget.product['name'].toString().trim().isNotEmpty) {
      productName = widget.product['name'].toString();
    }

    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      backgroundColor: AppColors.primaryColor,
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
        productName,
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      centerTitle: true,

      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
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

  Widget _buildProductImages(ProductDetailsProvider productProvider) {
    // Use data from provider if available, otherwise use widget.product
    final images = productProvider.productDetails != null
        ? productProvider.productImages
        : _extractProductImageUrls(widget.product);

    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          PageView.builder(
            controller: _imagePageController,
            onPageChanged: (index) {
              setState(() {
                _currentImageIndex = index;
              });
            },
            itemCount: images.isNotEmpty ? images.length : 1,
            itemBuilder: (context, index) {
              final String? image = images.isNotEmpty
                  ? (images[index] is Map
                        ? images[index]['image']
                        : images[index].toString())
                  : null;

              return GestureDetector(
                onTap: () {
                  if (images.isNotEmpty) {
                    // Convert dynamic list to full URLs (prefix base when needed)
                    final List<String> imageUrls = images
                        .map((img) {
                          final String raw = (img is Map)
                              ? (img['image']?.toString() ?? '')
                              : img.toString();
                          if (raw.isEmpty) return '';
                          final String normalized =
                              raw.startsWith('http://') ||
                                  raw.startsWith('https://')
                              ? raw
                              : AppApiUrl.imageUrl + raw;
                          return normalized;
                        })
                        .where((url) => url.isNotEmpty)
                        .toList();

                    _showFullScreenImage(imageUrls, index);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        spreadRadius: 0,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        _buildDetailsImage(image),
                        // Zoom icon overlay
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.fullscreen_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          if (images.length > 1)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(images.length, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentImageIndex == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: _currentImageIndex == index
                          ? AppColors.primaryColor
                          : AppColors.primaryColor.withOpacity(0.3),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProductInfo(ProductDetailsProvider productProvider) {
    // Use provider data if available, otherwise use passed product data
    final productName = productProvider.productDetails != null
        ? productProvider.productName
        : (widget.product['product_name'] as String?) ??
              (widget.product['name'] as String?) ??
              '';

    final categoryName = productProvider.productDetails != null
        ? productProvider.categoryName
        : (widget.product['category_name'] as String?) ?? '';

    final price = productProvider.productDetails != null
        ? productProvider.productPrice
        : (widget.product['price'] ?? widget.product['product_price'] ?? 0)
              .toDouble();

    // Get like status (0 or 1) for heart icon color
    final likeStatus = productProvider.productDetails != null
        ? productProvider.likeStatus
        : (widget.product['like_status'] ?? 0).toInt();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      width: MediaQuery.of(context).size.width * 90 / 100,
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
            productName,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            categoryName,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 16,
              color: AppColors.textColor.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 16),
          if (widget.product['price_status'] == 1)
            Row(
              children: [
                SizedBox(
                  width: 250,
                  child: Text(
                    '${AppConstants.currency}${price.toStringAsFixed(2)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
                const Spacer(),
                // Likes display with tap functionality
                // In the _buildProductInfo method, replace the GestureDetector with:
                GestureDetector(
                  onTap: productProvider.isLoading
                      ? null // Disable tap when loading
                      : () {
                          _handleLikeUnlike(productProvider);
                        },
                  child: productProvider.isLoading
                      ? SizedBox(
                          width: 30,
                          height: 30,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.red,
                            ),
                          ),
                        )
                      : Icon(
                          Icons.favorite,
                          color: likeStatus == 1 ? Colors.red : Colors.grey,
                          size: 30,
                        ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildProductStockInfo(ProductDetailsProvider productProvider) {
    // Use provider data if available, otherwise fallback to passed product data
    final minOrderQty = productProvider.productDetails != null
        ? productProvider.minOrderQty
        : (widget.product['quantity'] ?? 0).toInt();

    final availableQty = productProvider.productDetails != null
        ? productProvider.availableQty
        : (widget.product['available_quantity'] ?? 0).toInt();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      width: MediaQuery.of(context).size.width * 90 / 100,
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
          // Product Name
          Text(
            "Availability",
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 12),

          // Minimum Order Qty and Available Qty Row
          Row(
            children: [
              // Minimum Order Quantity
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Min Order Qty",
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                        color: AppColors.textColor.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      minOrderQty.toString(),
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),

              // Available Quantity
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Available Qty",
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                        color: AppColors.textColor.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      availableQty.toString(),
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductDescription(ProductDetailsProvider productProvider) {
    final description = productProvider.productDetails != null
        ? productProvider.productDescription
        : (widget.product['description'] as String?) ?? '';

    if (description.isEmpty) return const SizedBox();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      width: MediaQuery.of(context).size.width * 90 / 100,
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
            AppLanguages.description,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 16,
              color: AppColors.textColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductSpecifications(ProductDetailsProvider productProvider) {
    final specifications = productProvider.productDetails != null
        ? productProvider.specifications
        : (widget.product['specification'] as String?) ?? '';

    final brandName = productProvider.productDetails != null
        ? productProvider.brandName
        : (widget.product['brand_name'] as String?) ?? '';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      width: MediaQuery.of(context).size.width * 90 / 100,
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
            AppLanguages.specifications,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 16),
          if (brandName.isNotEmpty) _buildSpecificationItem('Brand', brandName),
          if (specifications.isNotEmpty)
            _buildSpecificationItem('Details', specifications),
        ],
      ),
    );
  }

  Widget _buildSpecificationItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                color: AppColors.textColor.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductOwnerDetails(ProductDetailsProvider productProvider) {
    final ownerDetails = _getOwnerDetails(productProvider);
    print("Owner Details : $ownerDetails");
    final bool hasValidPhone = ownerDetails['hasValidPhone'] as bool;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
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
              Icon(Icons.person, color: AppColors.primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Product Owner Details',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildOwnerDetailItem(
            Icons.business,
            'Business Name',
            ownerDetails['businessName']!,
            isClickable: true,
          ),

          _buildOwnerDetailItem(
            Icons.person_outline,
            'Name',
            ownerDetails['name']!,
            isClickable: true,
          ),

          ownerDetails['phone']!.isNotEmpty
              ? _buildOwnerDetailItem(
                  Icons.phone,
                  'Mobile',
                  ownerDetails['phone']!,
                  onTap: hasValidPhone
                      ? () => _makePhoneCall(ownerDetails['phone']!)
                      : null,
                  isClickable: hasValidPhone,
                )
              : _buildOwnerDetailItem(
                  Icons.phone_disabled,
                  'Mobile',
                  'Not available',
                  isClickable: false,
                ),

          if (ownerDetails['email']!.isNotEmpty)
            _buildOwnerDetailItem(
              Icons.email,
              'Email',
              ownerDetails['email']!,
              onTap: () => _sendEmail(ownerDetails['email']!),
              isClickable: true,
            ),

          _buildOwnerDetailItem(
            Icons.location_on,
            'Location',
            ownerDetails['location']!,
            isClickable: true,
          ),

          const SizedBox(height: 12),

          // Action buttons - only show if phone number is valid
          hasValidPhone
              ? Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _makePhoneCall(ownerDetails['phone']!),
                        icon: const Icon(
                          Icons.phone,
                          color: Colors.white,
                          size: 18,
                        ),
                        label: Text(
                          'Call',
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _sendSMS(ownerDetails['phone']!),
                        icon: const Icon(
                          Icons.message,
                          color: Colors.white,
                          size: 18,
                        ),
                        label: Text(
                          'SMS',
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      'Contact number not available',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),

          const SizedBox(height: 12),

          if (ownerDetails['isVerified'] == 'true')
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified, color: AppColors.primaryColor, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Verified Seller',
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOwnerDetailItem(
    IconData icon,
    String label,
    String value, {
    Function()? onTap,
    bool isClickable = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: AppColors.primaryColor.withOpacity(0.7),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 12,
                      color: AppColors.textColor.withOpacity(0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          value,
                          style: TextStyle(
                            fontFamily: AppFonts.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isClickable
                                ? AppColors.primaryColor
                                : AppColors.textColor,
                          ),
                        ),
                      ),
                      if (isClickable && onTap != null)
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: AppColors.primaryColor,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleLikeUnlike(ProductDetailsProvider productProvider) async {
    try {
      // Get product ID from provider or widget
      final productData = productProvider.productDetails ?? widget.product;
      dynamic rawProductId = productData['product_id'] ?? productData['id'];
      int? productId;

      if (rawProductId is int) {
        productId = rawProductId;
      } else if (rawProductId is String) {
        productId = int.tryParse(rawProductId);
      }

      // Get user ID (replace 14 with actual user ID from your auth system)
      final String raw = await AppLocalStorage.getUserData();
      final dynamic userData = raw.isNotEmpty ? jsonDecode(raw) : {};
      final int userId = userData['userDataArray']?['user_id'] ?? 0;

      if (productId != null && productId > 0) {
        // Call the like/unlike API
        await productProvider.likeUnlikeApi(
          productId.toString(),
          userId.toString(),
        );

        // Refresh the product details to get updated like status
        await productProvider.fetchProductDetails(
          userId: userId,
          productId: productId,
        );

        // Show success message
        AppSnackbar.showSuccess(
          context,
          message: productProvider.likeStatus == 1
              ? 'Product liked successfully!'
              : 'Product unliked successfully!',
        );
      } else {}
    } catch (e) {
      print('❌ Error in like/unlike: $e');
      AppSnackbar.showError(context, message: 'Failed to update like status');
    }
  }
}

// Image helper functions
List<String> _extractProductImageUrls(Map<String, dynamic> product) {
  final List<String> results = [];

  final dynamic imagesCandidate =
      product['images'] ??
      product['product_images'] ??
      product['product_images_arr'] ??
      product['image_arr'] ??
      product['product_image_arr'];

  if (imagesCandidate is List) {
    for (final item in imagesCandidate) {
      if (item is Map) {
        final dynamic v = item['image'] ?? item['file'] ?? item['url'];
        final String? s = _sanitizeImageField(v);
        if (s != null) results.add(s);
      } else if (item is String) {
        final String? s = _sanitizeImageField(item);
        if (s != null) results.add(s);
      }
    }
  }

  final String? single = _sanitizeImageField(product['image']);
  if (single != null && results.isEmpty) results.add(single);
  print("Images $single");

  return results
      .map(
        (v) => v.startsWith('http://') || v.startsWith('https://')
            ? v
            : '${AppApiUrl.imageUrl}$v',
      )
      .toList();
}

String? _sanitizeImageField(dynamic value) {
  if (value == null || value is! String) return null;
  final String trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  final String lower = trimmed.toLowerCase();
  if (lower == 'na' ||
      lower == 'n/a' ||
      lower == 'null' ||
      lower == 'nil' ||
      lower == 'undefined' ||
      lower == '-') {
    return null;
  }
  return trimmed;
}

Widget _buildDetailsImage(String? url) {
  print("Image filename received: $url");

  if (url == null || url.isEmpty) {
    return Image.asset(
      AppImages.categoryPlaceholder,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
  }

  final fullUrl = AppApiUrl.imageUrl + url;

  return Image.network(
    fullUrl,
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: (context, error, stackTrace) {
      return Image.asset(
        AppImages.categoryPlaceholder,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    },
    loadingBuilder: (context, child, loadingProgress) {
      if (loadingProgress == null) return child;

      return shimmerPlaceholder(height: 200); // 👈 replace with your size
    },
  );
}

Widget shimmerPlaceholder({double? width, double? height}) {
  return Shimmer.fromColors(
    baseColor: Colors.grey.shade300,
    highlightColor: Colors.grey.shade100,
    child: Container(
      width: width ?? double.infinity,
      height: height ?? 200,
      color: Colors.white,
    ),
  );
}

// Full-screen image viewer with zoom functionality
class FullScreenImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const FullScreenImageViewer({
    super.key,
    required this.images,
    this.initialIndex = 0,
  });

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black.withOpacity(0.8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '${_currentIndex + 1} of ${widget.images.length}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemCount: widget.images.length,
            itemBuilder: (context, index) {
              final imageUrl = widget.images[index];
              return PhotoView(
                imageProvider: NetworkImage(imageUrl),
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 3.0,
                initialScale: PhotoViewComputedScale.contained,
                backgroundDecoration: const BoxDecoration(color: Colors.black),
                loadingBuilder: (context, event) => Center(
                  child: SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      value: event == null
                          ? null
                          : event.cumulativeBytesLoaded /
                                event.expectedTotalBytes!,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, color: Colors.white, size: 64),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load image',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: AppFonts.fontFamily,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          // Navigation arrows for multiple images
          if (widget.images.length > 1) ...[
            // Previous button
            if (_currentIndex > 0)
              Positioned(
                left: 20,
                top: 0,
                bottom: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Icon(
                        Icons.chevron_left,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ),
            // Next button
            if (_currentIndex < widget.images.length - 1)
              Positioned(
                right: 20,
                top: 0,
                bottom: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Icon(
                        Icons.chevron_right,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ),
          ],
          // Page indicators
          if (widget.images.length > 1)
            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.images.length, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentIndex == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: _currentIndex == index
                          ? AppColors.primaryColor
                          : Colors.white.withOpacity(0.5),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}
