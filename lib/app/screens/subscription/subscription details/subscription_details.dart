import 'package:TechXChange/app/utilities/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../../providers/subscription_provider.dart';
import '../../../utilities/app_colors.dart';
import '../../../utilities/app_fonts.dart';
import '../../../utilities/app_routes.dart';
import '../../../utilities/subscription_purchase_flow.dart';

class SubscriptionDetailsScreen extends StatefulWidget {
  const SubscriptionDetailsScreen({super.key});

  @override
  State<SubscriptionDetailsScreen> createState() =>
      _SubscriptionDetailsScreenState();
}

class _SubscriptionDetailsScreenState extends State<SubscriptionDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<SubscriptionProvider>(
        context,
        listen: false,
      );
      provider.myCurrentSubscription(context);
      provider.fetchUsageStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SubscriptionProvider>(context);
    return Scaffold(
      appBar: _buildAppBar(),
      body: provider.isLoading
          ? _buildShimmerLoading()
          : provider.errorMessage != null
          ? _buildErrorState(provider.errorMessage!)
          : _buildContent(provider),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.primaryColor,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: AppColors.whiteColor),
        onPressed: () => Navigator.pop(context),
      ),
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
      title: Text(
        'Subscription Details',
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.whiteColor,
        ),
      ),
    );
  }

  /// Get status label from status code
  String getStatusLabel(int status) {
    switch (status) {
      case 0:
        return "Active";
      case 1:
        return "Expired";
      case 2:
        return "Cancelled";
      default:
        return "Unknown";
    }
  }

  /// Get status color from status code
  Color getStatusColor(int status) {
    switch (status) {
      case 0:
        return const Color(0xFF4CAF50); // Green
      case 1:
        return const Color(0xFFFF9800); // Orange
      case 2:
        return const Color(0xFFE53935); // Red
      default:
        return Colors.grey;
    }
  }

  /// Check if subscription data is empty or contains only NA/null values
  bool _isDataEmptyOrNA(Map<String, dynamic> data) {
    if (data.isEmpty) return true;

    // Check if all important fields are null, empty, or "NA"
    final importantFields = [
      'plan_name',
      'amount',
      'status',
      'start_date',
      'end_date',
    ];

    for (final field in importantFields) {
      final value = data[field]?.toString().toLowerCase();
      if (value != null &&
          value.isNotEmpty &&
          value != 'na' &&
          value != 'null') {
        return false; // Found at least one valid field
      }
    }

    return true; // All important fields are empty/NA
  }

  /// Build no subscription state with better UI
  Widget _buildNoSubscriptionState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.diamond_outlined,
                size: 64,
                color: AppColors.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Subscription Plan Found',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'You don\'t have an active subscription plan.\nChoose a plan that suits your business needs.',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 16,
                color: AppColors.textSecondaryColor,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.subscription),
                    icon: const Icon(Icons.upgrade, size: 20),
                    label: const Text('View Plans'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => SubscriptionPurchaseFlow.showPurchaseFlow(
                      context,
                      planName: "Plan A",
                      type: "Free",
                      days: "10",
                      amount: "89",
                      paymentStatus: "1", // 1 for cash
                      paymentType: "2", // 2 for online
                      productLimit: "12",
                      unlimitedProducts: "0",
                      imageLimit: "12",
                      unlimitedImages: "0",
                      searchLimit: "12",
                      unlimitedSearchLimit: "0",
                      provider: Provider.of<SubscriptionProvider>(
                        context,
                        listen: false,
                      ),
                    ),
                    icon: const Icon(Icons.shopping_cart, size: 20),
                    label: const Text('Buy Now'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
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

  /// Show big status badge with icon
  Widget _statusBadge(int status) {
    final label = getStatusLabel(status);
    final color = getStatusColor(status);

    IconData icon;
    if (status == 0) {
      icon = Icons.check_circle;
    } else if (status == 1) {
      icon = Icons.access_time;
    } else {
      icon = Icons.cancel;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Warning message for expired/cancelled
  Widget _statusWarning(int status) {
    if (status == 1) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          "⚠️ Your subscription has expired. Please upgrade to continue.",
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            color: Colors.orange.shade700,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      );
    } else if (status == 2) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          "❌ Your subscription was cancelled. Please upgrade to reactivate.",
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            color: Colors.red.shade600,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildShimmerLoading() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Status badge shimmer
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 40,
              width: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Main card shimmer
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 400,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Buttons shimmer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  height: 50,
                  width: 150,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  height: 50,
                  width: 150,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.errorColor),
            const SizedBox(height: 16),
            Text(
              'Error Loading Subscription',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                color: AppColors.textSecondaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Provider.of<SubscriptionProvider>(
                  context,
                  listen: false,
                ).myCurrentSubscription(context);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(SubscriptionProvider provider) {
    final data = provider.currentSubscriptionEntry;

    // Check if data is null, empty, or contains only NA/null values
    if (data == null || data.isEmpty || _isDataEmptyOrNA(data)) {
      return _buildNoSubscriptionState();
    }
    print("Subscription Data : $data");
    final int status = int.tryParse(data['status']?.toString() ?? '-1') ?? -1;
    final String planName = data['plan_name']?.toString() ?? 'Plan';
    final String amount = data['amount']?.toString() ?? '0.00';
    final String paymentType = data['payment_type_label']?.toString() ?? '';
    final String start = data['start_date']?.toString() ?? 'N/A';
    final String end = data['end_date']?.toString() ?? 'N/A';
    // Get usage statistics
    final usageStats = provider.usageStats;
    final int productsUploaded = usageStats['products_uploaded'] ?? 0;
    final int imagesUploaded = usageStats['images_uploaded'] ?? 0;
    final int searchesPerformed = usageStats['searches_performed'] ?? 0;

    print("Usage Stats: $usageStats");
    print("Products Uploaded: $productsUploaded");
    print("Images Uploaded: $imagesUploaded");
    print("Searches Performed: $searchesPerformed");

    // Get limits from subscription data
    final dynamic productLimitValue = data['product_limit'];
    final dynamic imageLimitValue = data['image_limit'];
    final dynamic searchLimitValue = data['search_limit'];

    print("Product Limit Value: $productLimitValue");
    print("Image Limit Value: $imageLimitValue");
    print("Search Limit Value: $searchLimitValue");
    print("Unlimited Products: ${data['unlimited_products']}");
    print("Unlimited Search Limit: ${data['unlimited_search_limit']}");

    final String productLimitRaw = productLimitValue?.toString() ?? '';
    final String imageLimitRaw = imageLimitValue?.toString() ?? '';
    final String searchLimitRaw = searchLimitValue?.toString() ?? '';

    // Determine if limits are unlimited
    // For your API, unlimited means the unlimited_* fields contain "Unlimited"
    final bool isProductUnlimited =
        data['unlimited_products']?.toString().toLowerCase().contains(
          'unlimited',
        ) ==
        true;
    final bool isImageUnlimited =
        data['unlimited_images']?.toString().toLowerCase().contains(
          'unlimited',
        ) ==
        true;
    final bool isSearchUnlimited =
        data['unlimited_search_limit']?.toString().toLowerCase().contains(
          'unlimited',
        ) ==
        true;

    print("Is Product Unlimited: $isProductUnlimited");
    print("Is Image Unlimited: $isImageUnlimited");
    print("Is Search Unlimited: $isSearchUnlimited");

    // Format display strings
    final String productLimit = isProductUnlimited
        ? 'Unlimited'
        : productLimitRaw.isNotEmpty
        ? '$productsUploaded / $productLimitRaw'
        : 'Limited';
    final String imageLimit = isImageUnlimited
        ? 'Unlimited'
        : imageLimitRaw.isNotEmpty
        ? '$imagesUploaded / $imageLimitRaw'
        : 'Limited';
    final String searchLimit = isSearchUnlimited
        ? 'Unlimited'
        : searchLimitRaw.isNotEmpty
        ? '$searchesPerformed / $searchLimitRaw'
        : 'Limited';

    print("Final Product Limit Display: $productLimit");
    print("Final Image Limit Display: $imageLimit");
    print("Final Search Limit Display: $searchLimit");
    final String days = data['days']?.toString() ?? 'N/A';
    final String price = data['amount']?.toString() ?? '0.00';

    final bool isFree = amount == '0.00';
    final Color primary = isFree
        ? const Color(0xFF9C27B0)
        : AppColors.primaryColor;
    final Color secondary = isFree
        ? const Color(0xFFE91E63)
        : AppColors.secondaryColor;
    final Color ok = const Color(0xFF4CAF50);
    final Color warn = const Color(0xFFFF9800);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _statusBadge(status),
          _statusWarning(status),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
              gradient: LinearGradient(
                colors: [primary, secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    planName,
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _kv(
                        'Start Date',
                        start,
                        Icons.calendar_month,
                        const Color(0xFF9C27B0),
                      ),
                      _kv(
                        'End Date',
                        end,
                        Icons.calendar_month,
                        const Color(0xFF9C27B0),
                      ),
                      _kv(
                        'Days',
                        days,
                        Icons.calendar_month,
                        const Color(0xFF9C27B0),
                      ),
                      _kv(
                        'Price',
                        '${AppConstants.currency}$price',
                        Icons.attach_money,
                        const Color(0xFF9C27B0),
                      ),
                      _kv(
                        'Payment Type',
                        paymentType,
                        Icons.credit_card,
                        const Color(0xFF9C27B0),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Limits',
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _limitRow(
                        'Products',
                        productLimit,
                        isProductUnlimited
                            ? ok
                            : (productLimitRaw.isNotEmpty &&
                                  productsUploaded <
                                      (int.tryParse(productLimitRaw) ?? 0))
                            ? ok
                            : warn,
                      ),
                      _limitRow(
                        'Images',
                        imageLimit,
                        isImageUnlimited
                            ? ok
                            : (imageLimitRaw.isNotEmpty &&
                                  imagesUploaded <
                                      (int.tryParse(imageLimitRaw) ?? 0))
                            ? ok
                            : warn,
                      ),
                      _limitRow(
                        'Search',
                        searchLimit,
                        isSearchUnlimited
                            ? ok
                            : (searchLimitRaw.isNotEmpty &&
                                  searchesPerformed <
                                      (int.tryParse(searchLimitRaw) ?? 0))
                            ? ok
                            : warn,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'All Details',
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _detailList(data),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Show only one button based on subscription status
          if (status == 0) // Active subscription - show Cancel button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final bool? confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Cancel Subscription',
                            style: TextStyle(
                              fontFamily: AppFonts.fontFamily,
                              fontSize: 15,
                            ),
                          ),
                          const Icon(Icons.warning),
                        ],
                      ),
                      content: Text(
                        'Are you sure you want to cancel your subscription?',
                        style: TextStyle(fontFamily: AppFonts.fontFamily),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(
                            'No',
                            style: TextStyle(fontFamily: AppFonts.fontFamily),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(
                            'Yes',
                            style: TextStyle(
                              fontFamily: AppFonts.fontFamily,
                              color: AppColors.errorColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await Provider.of<SubscriptionProvider>(
                      context,
                      listen: false,
                    ).cancelSubscription(context);
                    setState(() {});
                  }
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                    color: AppColors.errorColor,
                    width: 1.5,
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(
                  Icons.cancel,
                  color: AppColors.errorColor,
                  size: 18,
                ),
                label: Text(
                  'Cancel Subscription',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.errorColor,
                  ),
                ),
              ),
            )
          else // No active subscription or expired/cancelled - show Upgrade button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.subscription),
                icon: const Icon(Icons.upgrade, color: Colors.white, size: 18),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                label: Text(
                  'Upgrade Plan',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),
          // Subscription History Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showSubscriptionHistory(context),
              icon: const Icon(Icons.history, size: 18),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.primaryColor, width: 1.5),
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 20,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              label: Text(
                'Subscription History',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _limitRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 12,
                color: AppColors.textColor.withOpacity(0.7),
              ),
            ),
          ),
          _chip(value, color.withOpacity(0.1), color),
        ],
      ),
    );
  }

  Widget _detailList(Map<String, dynamic> data) {
    String v(dynamic x) => (x == null || x.toString().toUpperCase() == 'NA')
        ? 'N/A'
        : x.toString();
    print("All Details Data : $data");
    // Get usage stats from provider

    final items = <MapEntry<String, String>>[
      MapEntry('Product Limit', v(data['product_limit'])),

      MapEntry('Image Limit', v(data['image_limit'])),

      MapEntry('Search Limit', v(data['search_limit'])),
    ];

    return Column(
      children: items
          .map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      e.key,
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 11,
                        color: AppColors.textColor.withOpacity(0.7),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: Text(
                      e.value,
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 12,
                        color: AppColors.textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _kv(String k, String v, IconData icon, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            SizedBox(
              child: Text(
                "$k : ",
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
            ),
            Expanded(
              child: Text(
                v,
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _chip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }

  /// Show subscription history dialog
  void _showSubscriptionHistory(BuildContext context) {
    final provider = Provider.of<SubscriptionProvider>(context, listen: false);

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.history, color: AppColors.primaryColor),
            const SizedBox(width: 8),
            Text(
              'Subscription History',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: provider.subscriptionHistory.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Previous Subscriptions',
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You don\'t have any expired or cancelled subscriptions.',
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 14,
                          color: AppColors.textSecondaryColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: provider.subscriptionHistory.length,
                  itemBuilder: (context, index) {
                    final subscription = provider.subscriptionHistory[index];
                    final status =
                        int.tryParse(
                          subscription['status']?.toString() ?? '-1',
                        ) ??
                        -1;
                    final planName =
                        subscription['plan_name']?.toString() ?? 'Unknown Plan';
                    final amount = subscription['amount']?.toString() ?? '0.00';
                    final startDate =
                        subscription['start_date']?.toString() ?? 'N/A';
                    final endDate =
                        subscription['end_date']?.toString() ?? 'N/A';
                    final statusLabel = getStatusLabel(status);
                    final statusColor = getStatusColor(status);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    planName,
                                    style: TextStyle(
                                      fontFamily: AppFonts.fontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textColor,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: statusColor,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    statusLabel,
                                    style: TextStyle(
                                      fontFamily: AppFonts.fontFamily,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: statusColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.attach_money,
                                  size: 16,
                                  color: AppColors.textSecondaryColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${AppConstants.currency}$amount',
                                  style: TextStyle(
                                    fontFamily: AppFonts.fontFamily,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_month,
                                  size: 16,
                                  color: AppColors.textSecondaryColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Start: $startDate',
                                  style: TextStyle(
                                    fontFamily: AppFonts.fontFamily,
                                    fontSize: 12,
                                    color: AppColors.textSecondaryColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_month,
                                  size: 16,
                                  color: AppColors.textSecondaryColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'End: $endDate',
                                  style: TextStyle(
                                    fontFamily: AppFonts.fontFamily,
                                    fontSize: 12,
                                    color: AppColors.textSecondaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Close',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                color: AppColors.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
