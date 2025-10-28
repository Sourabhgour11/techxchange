import 'package:TechXChange/app/utilities/app_api_url.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/my_products_provider.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_constants.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_languages.dart';
import '../../utilities/app_routes.dart';
import '../../utilities/app_Images.dart';

class MyProductsScreen extends StatefulWidget {
  const MyProductsScreen({super.key});

  @override
  State<MyProductsScreen> createState() => _MyProductsScreenState();
}

class _MyProductsScreenState extends State<MyProductsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  final TextEditingController _searchController = TextEditingController();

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
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MyProductsProvider(),
      child: Consumer<MyProductsProvider>(
        builder: (context, myProductsProvider, child) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: _buildAppBar(),
            body: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: RefreshIndicator(
                      onRefresh: () async {
                        await myProductsProvider.refreshData();
                      },
                      child: Column(
                        children: [
                          // _buildHeader(myProductsProvider),
                          const SizedBox(height: 15),

                          _buildSearchAndFilter(myProductsProvider),
                          const SizedBox(height: 15),

                          SizedBox(
                            width: MediaQuery.of(context).size.width * 90 / 100,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SingleChildScrollView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  scrollDirection: Axis.horizontal,
                                  child: SizedBox(
                                    height:
                                        MediaQuery.of(context).size.height *
                                        20 /
                                        100,
                                    width:
                                        MediaQuery.of(context).size.width *
                                        90 /
                                        100,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            myProductsProvider.setStatusFilter(
                                              'all',
                                            );
                                          },
                                          child: Container(
                                            width:
                                                MediaQuery.of(
                                                  context,
                                                ).size.width *
                                                20 /
                                                100,
                                            height:
                                                MediaQuery.of(
                                                  context,
                                                ).size.height *
                                                18 /
                                                100,
                                            decoration: BoxDecoration(
                                              color: AppColors.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border:
                                                  myProductsProvider
                                                          .statusFilter ==
                                                      'all'
                                                  ? Border.all(
                                                      color: AppColors
                                                          .primaryColor,
                                                      width: 2,
                                                    )
                                                  : null,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.05),
                                                  blurRadius: 10,
                                                  spreadRadius: 0,
                                                  offset: const Offset(0, 5),
                                                ),
                                              ],
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Container(
                                                  width:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width *
                                                      10 /
                                                      100,
                                                  height:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width *
                                                      10 /
                                                      100,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        myProductsProvider
                                                                .statusFilter ==
                                                            'all'
                                                        ? AppColors.primaryColor
                                                              .withOpacity(0.5)
                                                        : AppColors.primaryColor
                                                              .withOpacity(0.2),

                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(
                                                    Icons.inventory_2_outlined,
                                                    color:
                                                        myProductsProvider
                                                                .statusFilter ==
                                                            'all'
                                                        ? AppColors.primaryColor
                                                        : AppColors.primaryColor
                                                              .withOpacity(0.6),

                                                    size: 16,
                                                  ),
                                                ),
                                                Text(
                                                  myProductsProvider
                                                      .totalProducts
                                                      .toString(),
                                                  style: TextStyle(
                                                    fontFamily:
                                                        AppFonts.fontFamily,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        myProductsProvider
                                                                .statusFilter ==
                                                            'all'
                                                        ? AppColors.primaryColor
                                                        : AppColors.grey400,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width *
                                                      16 /
                                                      100,
                                                  child: Text(
                                                    'Total Products',

                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontFamily:
                                                          AppFonts.fontFamily,
                                                      fontSize: 11,
                                                      color:
                                                          myProductsProvider
                                                                  .statusFilter ==
                                                              'all'
                                                          ? AppColors
                                                                .primaryColor
                                                          : AppColors.grey400,
                                                      fontWeight:
                                                          myProductsProvider
                                                                  .statusFilter ==
                                                              'all'
                                                          ? FontWeight.w600
                                                          : FontWeight.w400,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            myProductsProvider.setStatusFilter(
                                              'published',
                                            );
                                          },
                                          child: Container(
                                            width:
                                                MediaQuery.of(
                                                  context,
                                                ).size.width *
                                                20 /
                                                100,
                                            height:
                                                MediaQuery.of(
                                                  context,
                                                ).size.height *
                                                18 /
                                                100,
                                            decoration: BoxDecoration(
                                              color: AppColors.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border:
                                                  myProductsProvider
                                                          .statusFilter ==
                                                      'published'
                                                  ? Border.all(
                                                      color:
                                                          AppColors.greenColor,
                                                      width: 2,
                                                    )
                                                  : null,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.05),
                                                  blurRadius: 10,
                                                  spreadRadius: 0,
                                                  offset: const Offset(0, 5),
                                                ),
                                              ],
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Container(
                                                  width:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width *
                                                      10 /
                                                      100,
                                                  height:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width *
                                                      10 /
                                                      100,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        myProductsProvider
                                                                .statusFilter ==
                                                            'published'
                                                        ? AppColors.greenColor
                                                              .withOpacity(0.5)
                                                        : AppColors.greenColor
                                                              .withOpacity(0.2),

                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(
                                                    Icons.check_circle_outline,
                                                    color:
                                                        myProductsProvider
                                                                .statusFilter ==
                                                            'published'
                                                        ? AppColors.greenColor
                                                        : AppColors.greenColor
                                                              .withOpacity(0.5)
                                                              .withOpacity(0.6),

                                                    size: 16,
                                                  ),
                                                ),
                                                Text(
                                                  myProductsProvider
                                                      .publishedProducts
                                                      .toString(),
                                                  style: TextStyle(
                                                    fontFamily:
                                                        AppFonts.fontFamily,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        myProductsProvider
                                                                .statusFilter ==
                                                            'published'
                                                        ? AppColors.greenColor
                                                        : AppColors.grey400,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width *
                                                      16 /
                                                      100,
                                                  child: Text(
                                                    'Published Products',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontFamily:
                                                          AppFonts.fontFamily,
                                                      fontSize: 11,
                                                      color:
                                                          myProductsProvider
                                                                  .statusFilter ==
                                                              'published'
                                                          ? AppColors.greenColor
                                                          : AppColors.grey400,
                                                      fontWeight:
                                                          myProductsProvider
                                                                  .statusFilter ==
                                                              'published'
                                                          ? FontWeight.w600
                                                          : FontWeight.w400,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            myProductsProvider.setStatusFilter(
                                              'pending',
                                            );
                                          },
                                          child: Container(
                                            width:
                                                MediaQuery.of(
                                                  context,
                                                ).size.width *
                                                20 /
                                                100,
                                            height:
                                                MediaQuery.of(
                                                  context,
                                                ).size.height *
                                                18 /
                                                100,
                                            decoration: BoxDecoration(
                                              color: AppColors.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border:
                                                  myProductsProvider
                                                          .statusFilter ==
                                                      'pending'
                                                  ? Border.all(
                                                      color:
                                                          AppColors.orangeColor,
                                                      width: 2,
                                                    )
                                                  : null,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.05),
                                                  blurRadius: 10,
                                                  spreadRadius: 0,
                                                  offset: const Offset(0, 5),
                                                ),
                                              ],
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Container(
                                                  width:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width *
                                                      10 /
                                                      100,
                                                  height:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width *
                                                      10 /
                                                      100,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        myProductsProvider
                                                                .statusFilter ==
                                                            'pending'
                                                        ? AppColors.orangeColor
                                                              .withOpacity(0.5)
                                                        : AppColors.orangeColor
                                                              .withOpacity(0.2),

                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(
                                                    Icons
                                                        .pending_actions_outlined,
                                                    color:
                                                        myProductsProvider
                                                                .statusFilter ==
                                                            'pending'
                                                        ? AppColors.orangeColor
                                                        : AppColors.orangeColor
                                                              .withOpacity(0.6),

                                                    size: 16,
                                                  ),
                                                ),
                                                Text(
                                                  myProductsProvider
                                                      .pendingProducts
                                                      .toString(),
                                                  style: TextStyle(
                                                    fontFamily:
                                                        AppFonts.fontFamily,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        myProductsProvider
                                                                .statusFilter ==
                                                            'pending'
                                                        ? AppColors.orangeColor
                                                        : AppColors.grey400,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width *
                                                      16 /
                                                      100,
                                                  child: Text(
                                                    'Pending Products',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontFamily:
                                                          AppFonts.fontFamily,
                                                      fontSize: 11,
                                                      color:
                                                          myProductsProvider
                                                                  .statusFilter ==
                                                              'pending'
                                                          ? AppColors
                                                                .orangeColor
                                                          : AppColors.grey400,
                                                      fontWeight:
                                                          myProductsProvider
                                                                  .statusFilter ==
                                                              'pending'
                                                          ? FontWeight.w600
                                                          : FontWeight.w400,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                        GestureDetector(
                                          onTap: () {
                                            myProductsProvider.setStatusFilter(
                                              'rejected',
                                            );
                                          },
                                          child: Container(
                                            width:
                                                MediaQuery.of(
                                                  context,
                                                ).size.width *
                                                20 /
                                                100,
                                            height:
                                                MediaQuery.of(
                                                  context,
                                                ).size.height *
                                                18 /
                                                100,
                                            decoration: BoxDecoration(
                                              color: AppColors.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border:
                                                  myProductsProvider
                                                          .statusFilter ==
                                                      'rejected'
                                                  ? Border.all(
                                                      color: AppColors.redColor,
                                                      width: 2,
                                                    )
                                                  : null,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.05),
                                                  blurRadius: 10,
                                                  spreadRadius: 0,
                                                  offset: const Offset(0, 5),
                                                ),
                                              ],
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Container(
                                                  width:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width *
                                                      10 /
                                                      100,
                                                  height:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width *
                                                      10 /
                                                      100,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        myProductsProvider
                                                                .statusFilter ==
                                                            'rejected'
                                                        ? AppColors.redColor
                                                              .withOpacity(0.5)
                                                        : AppColors.redColor
                                                              .withOpacity(0.2),

                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(
                                                    Icons.cancel_outlined,
                                                    color:
                                                        myProductsProvider
                                                                .statusFilter ==
                                                            'rejected'
                                                        ? AppColors.redColor
                                                        : AppColors.redColor
                                                              .withOpacity(0.6),

                                                    size: 16,
                                                  ),
                                                ),
                                                Text(
                                                  myProductsProvider
                                                      .rejectedProducts
                                                      .toString(),
                                                  style: TextStyle(
                                                    fontFamily:
                                                        AppFonts.fontFamily,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        myProductsProvider
                                                                .statusFilter ==
                                                            'rejected'
                                                        ? AppColors.redColor
                                                        : AppColors.grey400,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width:
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width *
                                                      16 /
                                                      100,
                                                  child: Text(
                                                    'Rejected Products',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontFamily:
                                                          AppFonts.fontFamily,
                                                      fontSize: 11,
                                                      color:
                                                          myProductsProvider
                                                                  .statusFilter ==
                                                              'rejected'
                                                          ? AppColors.redColor
                                                          : AppColors.grey400,
                                                      fontWeight:
                                                          myProductsProvider
                                                                  .statusFilter ==
                                                              'rejected'
                                                          ? FontWeight.w600
                                                          : FontWeight.w400,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // const SizedBox(height: 15),
                          // _buildStatsCards(myProductsProvider),
                          const SizedBox(height: 10),
                          _buildProductsList(myProductsProvider),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            floatingActionButton: _buildFloatingActionButton(),
          );
        },
      ),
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
      title: Text(
        AppLanguages.myProducts,
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.whiteColor,
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter(MyProductsProvider myProductsProvider) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 90 / 100,
      child: Column(
        children: [
          // Search Bar (existing code remains the same)
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  spreadRadius: 0,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                myProductsProvider.setSearchQuery(value);
              },
              decoration: InputDecoration(
                hintText: myProductsProvider.isListening
                    ? 'Listening... ${myProductsProvider.lastWords}'
                    : AppLanguages.searchProducts,
                hintStyle: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  color: myProductsProvider.isListening
                      ? AppColors.primaryColor
                      : AppColors.textSecondaryColor,
                ),
                filled: myProductsProvider.isListening,
                fillColor: myProductsProvider.isListening
                    ? Colors.red.withOpacity(0.05)
                    : null,
                prefixIcon: Icon(Icons.search, color: AppColors.primaryColor),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Speech to text button
                    Container(
                      decoration: BoxDecoration(
                        color: myProductsProvider.isListening
                            ? Colors.red.withOpacity(0.1)
                            : AppColors.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: IconButton(
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            myProductsProvider.isListening
                                ? Icons.mic
                                : Icons.mic_none,
                            key: ValueKey(myProductsProvider.isListening),
                            color: myProductsProvider.isListening
                                ? Colors.red
                                : AppColors.primaryColor,
                            size: 20,
                          ),
                        ),
                        onPressed: () {
                          if (myProductsProvider.speechAvailable) {
                            myProductsProvider.toggleListening();
                          } else {
                            // Show a message or try to initialize speech again
                            print(
                              'Speech not available. Trying to initialize...',
                            );
                            myProductsProvider.initSpeech();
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
                        tooltip: myProductsProvider.speechAvailable
                            ? (myProductsProvider.isListening
                                  ? 'Stop listening'
                                  : 'Start voice search')
                            : 'Speech not available',
                        padding: const EdgeInsets.all(6),
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                      ),
                    ),
                    // Clear button
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: AppColors.textSecondaryColor,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          myProductsProvider.setSearchQuery('');
                        },
                        tooltip: 'Clear search',
                      ),
                  ],
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 16,
                color: AppColors.textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsList(MyProductsProvider myProductsProvider) {
    if (myProductsProvider.isLoading) {
      return const Expanded(
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primaryColor),
        ),
      );
    }

    if (myProductsProvider.filteredProducts.isEmpty) {
      return Expanded(child: _buildEmptyState());
    }

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.5,
          ),
          itemCount: myProductsProvider.filteredProducts.length,
          itemBuilder: (context, index) {
            final product = myProductsProvider.filteredProducts[index];
            return _buildProductCard(product, myProductsProvider);
          },
        ),
      ),
    );
  }

  Widget _buildProductCard(
    Map<String, dynamic> product,
    MyProductsProvider myProductsProvider,
  ) {
    print('Product Build Card: $product');
    return GestureDetector(
      onTap: () {
        _showProductOptions(product, myProductsProvider);
      },
      child: Container(
        height: MediaQuery.of(context).size.height * 30 / 100,
        width: MediaQuery.of(context).size.width * 45 / 100,
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image with Status Badge
            SizedBox(
              height: MediaQuery.of(context).size.width * 45 / 100,
              width: MediaQuery.of(context).size.width * 45 / 100,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      child: _buildProductImage(product['image']),
                    ),
                  ),
                  // Status Badge
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _buildStatusBadge(product['status']),
                  ),
                  // Image Count Badge
                  Positioned(
                    top: 8,
                    left: 8,
                    child: _buildImageCountBadge(_getImageCount(product)),
                  ),
                ],
              ),
            ), // Product Details
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Name
                    Text(
                      product['name'],
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product['brand'] ?? 'Unknown',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.greyColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product['category'] ?? 'Unknown',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Price
                    Expanded(
                      child: Text(
                        '${AppConstants.currency}${int.parse(product['price']).toStringAsFixed(2)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E88E5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(String imageUrl) {
    print("Image Url : $imageUrl");

    // Check if image is empty or null
    if (imageUrl.isEmpty || imageUrl == 'null' || imageUrl == '') {
      print("Empty image URL, showing placeholder");
      return _buildImagePlaceholder();
    }

    // Construct full URL
    final fullImageUrl = AppApiUrl.imageUrl + imageUrl;
    print("Full image URL: $fullImageUrl");

    // Use NetworkImage for valid URLs with enhanced error handling
    return Image.network(
      fullImageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        print(
          "Image loading progress: ${loadingProgress.cumulativeBytesLoaded}/${loadingProgress.expectedTotalBytes}",
        );
        return _buildImagePlaceholder(
          showLoading: true,
          progress: loadingProgress.expectedTotalBytes != null
              ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
              : null,
        );
      },
      errorBuilder: (context, error, stackTrace) {
        print("Image loading error: $error");
        print("Stack trace: $stackTrace");
        print("Showing error placeholder for URL: $fullImageUrl");

        // Check if it's a 404 error specifically
        if (error.toString().contains('404') ||
            error.toString().contains('Not Found')) {
          print("404 Error detected - image not found on server");
        }

        return _buildImagePlaceholder(showError: true);
      },
      // Add timeout and retry options
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 300),
          child: child,
        );
      },
    );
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
              width: 120,
              height: 120,
              fit: BoxFit.contain,
            ),
          ] else ...[
            // Use AppImages.categoryPlaceholder for empty state
            Image.asset(
              AppImages.categoryPlaceholder,
              width: 120,
              height: 120,
              fit: BoxFit.contain,
            ),

            // Fallback to icon if asset fails to load
          ],
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    print("Status : $status");
    Color color;
    String text;

    switch (status) {
      case 'published':
        color = AppColors.greenColor;
        text = AppLanguages.productPublished;
        break;
      case 'pending':
        color = AppColors.orangeColor;
        text = AppLanguages.productPending;
        break;
      case 'rejected':
        color = AppColors.redColor;
        text = AppLanguages.productRejected;
        break;
      default:
        color = AppColors.greyColor;
        text = 'Unknown';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: AppColors.whiteColor,
        ),
      ),
    );
  }

  int _getImageCount(Map<String, dynamic> product) {
    try {
      // Check if images are in the raw field
      if (product.containsKey('raw') && product['raw'] is Map) {
        final rawData = product['raw'] as Map<String, dynamic>;
        final images = rawData['images'];

        if (images is List) {
          print('Found ${images.length} images in raw.images');
          return images.length;
        }
      }

      // Fallback: check direct images field
      final images = product['images'];
      if (images is List) {
        print('Found ${images.length} images in direct images field');
        return images.length;
      }

      // Fallback: check if there's a single image
      final singleImage = product['image'];
      if (singleImage != null && singleImage.toString().isNotEmpty) {
        print('Found 1 single image');
        return 1;
      }

      print('No images found, returning 0');
      return 0;
    } catch (e) {
      print('Error getting image count: $e');
      return 0;
    }
  }

  Widget _buildImageCountBadge(int imageCount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.photo_library_outlined, color: Colors.white, size: 12),
          const SizedBox(width: 2),
          Text(
            imageCount.toString(),
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final myProductsProvider = Provider.of<MyProductsProvider>(
      context,
      listen: false,
    );

    String emptyMessage = AppLanguages.noProductsFound;
    String emptyDescription = AppLanguages.noProductsDescription;

    if (myProductsProvider.statusFilter != 'all') {
      emptyMessage = 'No ${myProductsProvider.statusFilter} products found';
      emptyDescription =
          'You don\'t have any ${myProductsProvider.statusFilter} products. '
          'Try changing the filter or add new products.';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(60),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              size: 60,
              color: AppColors.primaryColor.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            emptyMessage,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            emptyDescription,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 14,
              color: AppColors.textSecondaryColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.pushNamed(context, AppRoutes.addProduct);
      },
      backgroundColor: AppColors.primaryColor,
      foregroundColor: AppColors.whiteColor,
      icon: const Icon(Icons.add),
      label: Text(
        AppLanguages.addNewProduct,
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showProductOptions(
    Map<String, dynamic> product,
    MyProductsProvider myProductsProvider,
  ) {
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                product['name'] ?? 'Product',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColor,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.edit_outlined,
                color: AppColors.primaryColor,
                size: 24,
              ),
              title: Text(
                AppLanguages.editProduct,
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textColor,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _navigateToEditProduct(product);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: Colors.red, size: 24),
              title: Text(
                AppLanguages.deleteProduct,
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.red,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(product, myProductsProvider);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _navigateToEditProduct(Map<String, dynamic> product) async {
    // Pass the raw product data which contains all the original API fields
    final rawProduct = product['raw'] ?? product;
    print('Navigating to edit product: ${rawProduct['product_name']}');

    final result = await Navigator.pushNamed(
      context,
      AppRoutes.editProduct,
      arguments: rawProduct,
    );

    print('Edit product navigation result: $result');

    // If product was successfully updated or deleted, refresh the products list
    if (mounted) {
      final myProductsProvider = Provider.of<MyProductsProvider>(
        context,
        listen: false,
      );

      if (result == true) {
        // Product was updated successfully
        print('Product updated successfully, refreshing data...');
        await myProductsProvider.refreshData();
        print('Data refreshed successfully');
      } else if (result == 'deleted') {
        // Product was deleted successfully
        print('Product deleted successfully, refreshing data...');
        await myProductsProvider.refreshData();
        print('Data refreshed successfully');
      } else {
        print('No refresh needed, result: $result');
      }
    }
  }

  void _showDeleteConfirmation(
    Map<String, dynamic> product,
    MyProductsProvider myProductsProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: AppColors.errorColor,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              'Delete Product',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${product['name']}"? This action cannot be undone.',
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            color: AppColors.textColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                color: AppColors.primaryColor,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              print("Delete Product Api Calling........");
              print("Product ID : ${product['id']}");
              await myProductsProvider.deleteProduct(context, product['id']);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorColor,
            ),
            child: Text(
              'Delete',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                color: AppColors.whiteColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
