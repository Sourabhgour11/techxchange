import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../providers/subscription_provider.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_routes.dart';
import '../../utilities/subscription_purchase_flow.dart';

class SubscriptionsScreen extends StatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  State<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends State<SubscriptionsScreen> {
  late final SubscriptionProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = SubscriptionProvider();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.fetchAvailableSubscriptions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: _buildAppBar(),
        body: Consumer<SubscriptionProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return subscriptionShimmer();
            }
            if (provider.errorMessage != null) {
              return Center(child: Text(provider.errorMessage!));
            }

            final plans = provider.availableSubscriptions;
            if (plans.isEmpty) {
              return const Center(child: Text('No plans available'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: plans.length,
              itemBuilder: (context, index) {
                final p = plans[index];
                final bool isFree =
                    (p['amount']?.toString() ?? '0.00') == '0.00';
                final Color brand = isFree
                    ? const Color(0xFF9C27B0)
                    : AppColors.primaryColor;
                final Color brand2 = isFree
                    ? const Color(0xFFE91E63)
                    : AppColors.secondaryColor;
                final String title = (p['plan_name'] ?? '').toString();
                final String days = (p['days'] ?? '').toString();
                final String amount = (p['amount'] ?? '0.00').toString();
                final String type = (p['type_label'] ?? p['type'] ?? '')
                    .toString();
                final String unlimitedProducts = (p['product_limit'] ?? '')
                    .toString();
                final String unlimitedSearch = (p['search_limit'] ?? '')
                    .toString();
                final String productLimit =
                    (p['product_limit']?.toString().isNotEmpty ?? false)
                    ? (p['product_limit']?.toString() ?? '0')
                    : 'Unlimited';

                final String imageLimit =
                    (p['image_limit']?.toString().isNotEmpty ?? false)
                    ? (p['image_limit']?.toString() ?? '0')
                    : 'Unlimited';
                final String searchLimit =
                    (p['search_limit']?.toString().isNotEmpty ?? false)
                    ? (p['search_limit']?.toString() ?? '0')
                    : 'Unlimited';
                final String createdAt = (p['created_at'] ?? '').toString();

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [brand, brand2],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontFamily: AppFonts.fontFamily,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                type,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Column format for all subscription details
                            _kv('Days', days, Icons.calendar_today, brand),
                            const SizedBox(height: 10),
                            _kv('Amount', amount, Icons.attach_money, brand),
                            const SizedBox(height: 10),
                            _kv(
                              'Products',
                              productLimit.isNotEmpty
                                  ? unlimitedProducts == '0'
                                        ? 'Unlimited'
                                        : productLimit
                                  : productLimit,
                              Icons.shopping_bag,
                              brand,
                            ),
                            const SizedBox(height: 10),
                            _kv(
                              'Uploade images for each product',
                              imageLimit.isNotEmpty
                                  ? unlimitedProducts == '0'
                                        ? 'Unlimited'
                                        : imageLimit
                                  : imageLimit,
                              Icons.image,
                              brand,
                            ),
                            const SizedBox(height: 10),
                            _kv(
                              'Search Limit',
                              searchLimit.isNotEmpty
                                  ? unlimitedSearch == '0'
                                        ? 'Unlimited'
                                        : searchLimit
                                  : searchLimit,
                              Icons.search,
                              brand,
                            ),
                            const SizedBox(height: 10),
                            if (createdAt.isNotEmpty)
                              _kv('Created', createdAt, Icons.schedule, brand),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: brand,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: () {
                                  SubscriptionPurchaseFlow.showPurchaseFlow(
                                    context,
                                    planName: title,
                                    type: type,
                                    days: days,
                                    amount: amount,
                                    paymentStatus: '1',
                                    paymentType: '2',
                                    productLimit:
                                        (p['product_limit']?.toString() ?? '0'),
                                    unlimitedProducts:
                                        (p['unlimited_products']?.toString() ??
                                        '0'),
                                    imageLimit:
                                        (p['image_limit']?.toString() ?? '0'),
                                    unlimitedImages:
                                        (p['unlimited_images']?.toString() ??
                                        '0'),
                                    searchLimit:
                                        (p['search_limit']?.toString() ?? '0'),
                                    unlimitedSearchLimit:
                                        (p['unlimited_search_limit']
                                            ?.toString() ??
                                        '0'),
                                    provider: provider,
                                    planDetails:
                                        p, // Pass the complete plan data
                                  );
                                },
                                child: Text(
                                  isFree
                                      ? 'Activate Free Plan'
                                      : 'Buy for $amount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  /// Single key-value row
  Widget _kv(String k, String v, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            '$k: $v',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
        ),
      ],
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
        icon: const Icon(Icons.arrow_back_ios, color: AppColors.whiteColor),
        onPressed: () =>
            Navigator.pushReplacementNamed(context, AppRoutes.home),
      ),
      title: Text(
        'Subscription Plans',
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.whiteColor,
        ),
      ),
    );
  }

  /// Shimmer placeholder
  Widget subscriptionShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 50,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                ),
                Container(
                  height: 120,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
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
