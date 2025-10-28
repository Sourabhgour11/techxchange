import 'package:flutter/material.dart';
import '../providers/subscription_provider.dart';
import '../utilities/app_colors.dart';
import '../utilities/app_fonts.dart';
import '../utilities/app_constants.dart';
import '../utilities/app_routes.dart';
import 'package:lottie/lottie.dart';

/// Utility class for subscription purchase flow
class SubscriptionPurchaseFlow {
  /// Show subscription purchase flow from any screen
  static void showPurchaseFlow(
    BuildContext context, {
    required String planName,
    required String type,
    required String days,
    required String amount,
    required String paymentStatus,
    required String paymentType,
    required String productLimit,
    required String unlimitedProducts,
    required String imageLimit,
    required String unlimitedImages,
    required String searchLimit,
    required String unlimitedSearchLimit,
    SubscriptionProvider? provider,
    Map<String, dynamic>? planDetails,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return _SubscriptionPurchaseDialog(
          planName: planName,
          type: type,
          days: days,
          amount: amount,
          paymentStatus: paymentStatus,
          paymentType: paymentType,
          productLimit: productLimit,
          unlimitedProducts: unlimitedProducts,
          imageLimit: imageLimit,
          unlimitedImages: unlimitedImages,
          searchLimit: searchLimit,
          unlimitedSearchLimit: unlimitedSearchLimit,
          provider: provider,
          planDetails: planDetails,
        );
      },
    );
  }
}

/// Dialog widget for subscription purchase flow
class _SubscriptionPurchaseDialog extends StatefulWidget {
  final String planName;
  final String type;
  final String days;
  final String amount;
  final String paymentStatus;
  final String paymentType;
  final String productLimit;
  final String unlimitedProducts;
  final String imageLimit;
  final String unlimitedImages;
  final String searchLimit;
  final String unlimitedSearchLimit;
  final SubscriptionProvider? provider;
  final Map<String, dynamic>? planDetails;

  const _SubscriptionPurchaseDialog({
    required this.planName,
    required this.type,
    required this.days,
    required this.amount,
    required this.paymentStatus,
    required this.paymentType,
    required this.productLimit,
    required this.unlimitedProducts,
    required this.imageLimit,
    required this.unlimitedImages,
    required this.searchLimit,
    required this.unlimitedSearchLimit,
    this.provider,
    this.planDetails,
  });

  @override
  State<_SubscriptionPurchaseDialog> createState() =>
      _SubscriptionPurchaseDialogState();
}

class _SubscriptionPurchaseDialogState
    extends State<_SubscriptionPurchaseDialog> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
            // Confirmation Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.shopping_cart,
                size: 48,
                color: AppColors.primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Confirm Purchase',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Are you sure you want to purchase this subscription plan?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 16,
                color: AppColors.textSecondaryColor,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            // Plan Details
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryColor.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Plan Details',
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildPlanDetailRow('Plan Name', widget.planName),
                  _buildPlanDetailRow('Type', _cleanTypeLabel(widget.type)),
                  _buildPlanDetailRow('Duration', '${widget.days} days'),
                  _buildPlanDetailRow(
                    'Amount',
                    '${AppConstants.currency}${widget.amount}',
                  ),
                  _buildPlanDetailRow(
                    'Payment',
                    widget.paymentStatus == '1' ? 'Cash' : 'Online',
                  ),
                  if (widget.planDetails != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Features & Limits',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildFeatureRow('Products', _getProductLimit()),
                    _buildFeatureRow('Images per Product', _getImageLimit()),
                    _buildFeatureRow('Search Limit', _getSearchLimit()),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoading
                        ? null
                        : () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.textSecondaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondaryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handlePurchase,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Purchase',
                            style: TextStyle(
                              fontFamily: AppFonts.fontFamily,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 14,
              color: AppColors.textSecondaryColor,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 13,
              color: AppColors.textSecondaryColor,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getProductLimit() {
    if (widget.planDetails == null) return 'N/A';
    final productLimit = widget.planDetails!['product_limit']?.toString();
    final unlimitedProducts = widget.planDetails!['unlimited_products']
        ?.toString();

    if (productLimit == null ||
        productLimit.isEmpty ||
        productLimit == 'null') {
      return unlimitedProducts?.toLowerCase().contains('unlimited') == true
          ? 'Unlimited'
          : 'Limited';
    }
    return productLimit;
  }

  String _getImageLimit() {
    if (widget.planDetails == null) return 'N/A';
    final imageLimit = widget.planDetails!['image_limit']?.toString();
    final unlimitedImages = widget.planDetails!['unlimited_images']?.toString();

    if (imageLimit == null || imageLimit.isEmpty || imageLimit == 'null') {
      return unlimitedImages?.toLowerCase().contains('unlimited') == true
          ? 'Unlimited'
          : 'Limited';
    }
    return imageLimit;
  }

  String _getSearchLimit() {
    if (widget.planDetails == null) return 'N/A';
    final searchLimit = widget.planDetails!['search_limit']?.toString();
    final unlimitedSearch = widget.planDetails!['unlimited_search_limit']
        ?.toString();

    if (searchLimit == null || searchLimit.isEmpty || searchLimit == 'null') {
      return unlimitedSearch?.toLowerCase().contains('unlimited') == true
          ? 'Unlimited'
          : 'Limited';
    }
    return searchLimit;
  }

  String _cleanTypeLabel(String type) {
    // Remove "Plan" from type labels like "Free Plan" -> "Free", "Paid Plan" -> "Paid"
    return type.replaceAll(' Plan', '').trim();
  }

  Future<void> _handlePurchase() async {
    setState(() {
      _isLoading = true;
    });

    // Use the passed provider or create a new one
    final provider = widget.provider ?? SubscriptionProvider();

    final success = await provider.addSubscription(
      planName: widget.planName,
      type: widget.type,
      days: widget.days,
      amount: widget.amount,
      paymentStatus: widget.paymentStatus,
      paymentType: widget.paymentType,
      productLimit: widget.productLimit,
      unlimitedProducts: widget.unlimitedProducts,
      imageLimit: widget.imageLimit,
      unlimitedImages: widget.unlimitedImages,
      searchLimit: widget.searchLimit,
      unlimitedSearchLimit: widget.unlimitedSearchLimit,
      context: context,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
      });

      if (success) {
        Navigator.of(context).pop(); // Close confirmation dialog
        _showSuccessPopup();
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Failed to purchase subscription',
              style: TextStyle(fontFamily: AppFonts.fontFamily),
            ),
            backgroundColor: AppColors.errorColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  void _showSuccessPopup() {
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
                const SizedBox(height: 20),
                Text(
                  'Congratulations!',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your subscription has been successfully purchased and activated!\nYou can now enjoy all the premium features!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 16,
                    color: const Color(0xFF424242),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // Close popup
                      AppConstants.isSubscribed = 1;
                      // Navigate to home screen
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.home,
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      'Continue to Home',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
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
}
