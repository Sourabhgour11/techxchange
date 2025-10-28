import 'dart:async';
import 'dart:convert';
import 'package:TechXChange/app/utilities/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/home_provider.dart';
import '../../utilities/app_api_url.dart';
import '../../providers/notification_provider.dart';
import '../../utilities/app_Images.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_bottom_bar.dart';
import '../../utilities/app_languages.dart';
import '../../utilities/app_localstorage.dart';
import '../../utilities/app_routes.dart';
import '../../utilities/app_exit_popup.dart';
import 'package:shimmer/shimmer.dart'; // Add this import
import '../../widgets/subscription.dart';

// ... your other imports remain the same

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin, ExitPopupMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Banner slider properties
  late PageController _pageController;
  int _currentBannerIndex = 0;
  late Timer _bannerTimer;
  int _bannerCount = 0;
  String? userImage;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeBannerSlider();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final data = await AppLocalStorage.getUserData();
    if (data.isNotEmpty) {
      final userData = jsonDecode(data.toString());
      setState(() {
        userImage = userData['userDataArray']?['image'];
      });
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

  void _initializeBannerSlider() {
    _pageController = PageController();
    _startBannerTimer();
  }

  void _startBannerTimer() {
    _bannerTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) return;
      final int bannerCount = _bannerCount;
      if (bannerCount <= 1) return; // Nothing to slide
      if (_pageController.hasClients) {
        final int nextIndex = (_currentBannerIndex + 1) % bannerCount;
        _currentBannerIndex = nextIndex;
        _pageController.animateToPage(
          _currentBannerIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _stopBannerTimer() {
    _bannerTimer.cancel();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    _stopBannerTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return wrapWithExitPopup(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (context) => HomeProvider()),
          ChangeNotifierProvider(create: (context) => NotificationProvider()),
        ],
        child: Scaffold(
          backgroundColor: AppColors.backgroundColor,
          drawer: _buildDrawer(),
          body: Consumer<HomeProvider>(
            builder: (context, homeProvider, child) {
              return AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: RefreshIndicator(
                        onRefresh: () async {
                          await homeProvider.refreshData();
                        },
                        child: homeProvider.isLoading
                            ? _buildLoadingState()
                            : CustomScrollView(
                                slivers: [
                                  _buildSliverAppBar(),
                                  SliverToBoxAdapter(
                                    child: Column(
                                      children: [
                                        const SizedBox(height: 16),
                                        _buildSearchBar(homeProvider),
                                        const SizedBox(height: 18),
                                        _buildBannerSection(homeProvider),
                                        const SizedBox(height: 20),
                                        AppConstants.isSubscribed == 0
                                            ? buildSubscriptionState(context)
                                            : _buildProductsSection(
                                                homeProvider,
                                              ),
                                        const SizedBox(height: 20),
                                      ],
                                    ),
                                  ),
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
                currentIndex: 0, // Home index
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
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      iconTheme: const IconThemeData(color: Colors.white, size: 30),
      expandedHeight: 180,
      floating: false,
      pinned: true,
      centerTitle: true,
      backgroundColor: AppColors.purpleBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Row(
          children: [
            Text(
              AppLanguages.appName,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: AppColors.purpleBackground,
                    blurRadius: 20,
                    spreadRadius: 5,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRect(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    shape: BoxShape.rectangle,
                    color: AppColors.whiteColor,
                  ),
                  child: Center(
                    child: Image.asset(
                      AppImages.logo,
                      width: 25,
                      height: 25,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        background: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            color: AppColors.purpleBackground,
          ),
          child: Center(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  Consumer<HomeProvider>(
                    builder: (context, home, _) {
                      if (home.isLoading) {
                        return _buildWelcomeTextShimmer();
                      }
                      return Text(
                        "Welcome! You're logged in as ${home.businessTypeName}.",
                        style: TextStyle(
                          fontFamily: AppFonts.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        Consumer<NotificationProvider>(
          builder: (context, notificationProvider, child) {
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.notifications_outlined,
                    color: Colors.white,
                    size: 35,
                  ),
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.notifications);
                  },
                ),
                if (notificationProvider.unreadCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                      ),
                      child: Text(
                        '${notificationProvider.unreadCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildWelcomeTextShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.white.withOpacity(0.3),
      highlightColor: Colors.white.withOpacity(0.6),
      child: Container(
        width: 250,
        height: 20,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.5),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return CustomScrollView(
      slivers: [
        _buildSliverAppBar(),
        SliverToBoxAdapter(
          child: Column(
            children: [
              const SizedBox(height: 16),
              _buildSearchBarShimmer(),
              const SizedBox(height: 18),
              _buildBannerShimmer(),
              const SizedBox(height: 20),
              _buildProductsShimmer(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBarShimmer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildBannerSection(HomeProvider homeProvider) {
    if (homeProvider.isLoading) {
      return _buildBannerShimmer();
    }

    final List<dynamic> banners = homeProvider.banners;
    if (banners.isEmpty) {
      return const SizedBox.shrink();
    }

    return _buildBannerSlider(homeProvider);
  }

  Widget _buildBannerShimmer() {
    return Container(
      height: 220,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Expanded(
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (index) {
              return Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.white,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(HomeProvider homeProvider) {
    // Debug print to help troubleshoot
    print(
      'Building search bar - Speech available: ${homeProvider.speechAvailable}',
    );
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
        controller: homeProvider.searchController,
        onChanged: homeProvider.searchProducts,
        decoration: InputDecoration(
          hintText: homeProvider.isListening
              ? 'Listening... ${homeProvider.lastWords}'
              : 'Search products...',
          hintStyle: TextStyle(
            fontFamily: AppFonts.fontFamily,
            color: homeProvider.isListening
                ? AppColors.purpleBackground
                : const Color(0xFF9E9E9E),
          ),
          filled: homeProvider.isListening,
          fillColor: homeProvider.isListening
              ? Colors.red.withOpacity(0.05)
              : null,
          prefixIcon: const Icon(
            Icons.search,
            color: AppColors.purpleBackground,
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Speech to text button - Always show for testing
              Container(
                decoration: BoxDecoration(
                  color: homeProvider.isListening
                      ? Colors.red.withOpacity(0.1)
                      : AppColors.purpleBackground.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: IconButton(
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      homeProvider.isListening ? Icons.mic : Icons.mic_none,
                      key: ValueKey(homeProvider.isListening),
                      color: homeProvider.isListening
                          ? Colors.red
                          : AppColors.purpleBackground,
                      size: 22,
                    ),
                  ),
                  onPressed: () {
                    if (homeProvider.speechAvailable) {
                      homeProvider.toggleListening();
                    } else {
                      // Show a message or try to initialize speech again
                      print('Speech not available. Trying to initialize...');
                      homeProvider.initSpeech();
                      // Show a snackbar to inform user
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Initializing speech recognition...'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                  tooltip: homeProvider.speechAvailable
                      ? (homeProvider.isListening
                            ? 'Stop listening'
                            : 'Start voice search')
                      : 'Speech not available',
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                ),
              ),
              // Clear button
              if (homeProvider.searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.purpleBackground,
                    size: 18,
                  ),
                  onPressed: () {
                    homeProvider.searchController.clear();
                    homeProvider.searchProducts('');
                  },
                  tooltip: 'Clear search',
                ),
            ],
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildBannerSlider(HomeProvider homeProvider) {
    final List<dynamic> banners = homeProvider.banners;
    _bannerCount = banners.length;

    return Container(
      height: 220,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentBannerIndex = index;
                });
              },
              itemCount: banners.length,
              itemBuilder: (context, index) {
                final banner = banners[index];
                final String? imagePath = banner['image'];
                final String networkImagePath =
                    '${AppApiUrl.imageUrl}/${imagePath ?? ''}';
                final String fallbackImage = AppImages.categoryPlaceholder;

                return Container(
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        _buildSafeNetworkImage(
                          networkImagePath,
                          placeholderAsset: fallbackImage,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 20,
                          left: 20,
                          right: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                banner['title'] ?? 'Featured Product',
                                style: TextStyle(
                                  fontFamily: AppFonts.fontFamily,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                banner['description'] ??
                                    'Discover amazing products',
                                style: TextStyle(
                                  fontFamily: AppFonts.fontFamily,
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(banners.length, (index) {
              final isActive = _currentBannerIndex == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: isActive
                      ? AppColors.purpleBackground
                      : AppColors.purpleBackground.withOpacity(0.3),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsSection(HomeProvider homeProvider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (homeProvider.isLoading)
                _buildSectionTitleShimmer()
              else
                Text(
                  'Featured Products',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF212121),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),

          // Loading shimmer for products
          if (homeProvider.isLoading)
            _buildProductsShimmer()
          else if (homeProvider.products.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40.0),
              child: Center(
                child: Text(
                  'No products found.',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: AppFonts.fontFamily,
                    color: Colors.grey,
                  ),
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.5,
              ),
              itemCount: homeProvider.products.length,
              itemBuilder: (context, index) {
                final product = homeProvider.products[index];
                return _buildProductCard(product);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitleShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: 150,
        height: 24,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildProductsShimmer() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.7,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image placeholder
                Expanded(
                  flex: 3,
                  child: Container(
                    margin: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // Content placeholder
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 14,
                          width: 120,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 10,
                          width: 180,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              height: 16,
                              width: 60,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              height: 16,
                              width: 40,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  // The rest of your methods remain the same...
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppColors.whiteColor,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),

            decoration: BoxDecoration(
              color: AppColors.purpleBackground,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.purpleBackground,
                  AppColors.purpleBackground.withOpacity(0.6),
                ],
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const SizedBox(height: 20),
                  userImage != null && userImage!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(40),
                          child: Image.network(
                            AppApiUrl.imageUrl + userImage!,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.person_outline,
                                size: 50,
                                color: Colors.white,
                              );
                            },
                          ),
                        )
                      : const Icon(
                          Icons.person_outline,
                          size: 50,
                          color: Colors.white,
                        ),

                  const SizedBox(height: 12),
                  Consumer<HomeProvider>(
                    builder: (context, home, _) => Text(
                      "Hi! ${home.businessTypeName}.",
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(
              Icons.add_circle,
              color: AppColors.purpleBackground,
            ),
            title: Text(
              'Add Product',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.addProduct);
            },
          ),
          ListTile(
            leading: const Icon(Icons.list, color: AppColors.purpleBackground),
            title: Text(
              'My Products',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.myProducts);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.subscriptions,
              color: AppColors.purpleBackground,
            ),
            title: Text(
              'Subscriptions Details',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.subscriptionDetails);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.person,
              color: AppColors.purpleBackground,
            ),
            title: Text(
              'Profile',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.productDetails,
          arguments: product,
        );
      },
      child: Container(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  child: _buildProductImageFromProduct(product),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['product_name'],
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF212121),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product['brand_name'],
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 11,
                        color: AppColors.accentDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      product['description'],
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 11,
                        color: const Color(0xFF616161),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // const SizedBox(height: 8),
                    if (product['price_status'] == 1)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${AppConstants.currency}${product['price'].toStringAsFixed(2)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppFonts.fontFamily,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.purpleBackground,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.favorite,
                            color: product['like_status'] == 1
                                ? Colors.red
                                : Colors.grey,
                            size: 18,
                          ),
                        ],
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

// Keep your existing image helper methods...
Widget _buildSafeAssetImage(String? assetPath, {String? placeholderAsset}) {
  final String fallback = placeholderAsset ?? AppImages.categoryPlaceholder;
  final String? chosen = _isInvalidImagePath(assetPath) ? fallback : assetPath;
  return Image.asset(
    chosen ?? fallback,
    width: double.infinity,
    height: double.infinity,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      return Image.asset(
        fallback,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
      );
    },
  );
}

Widget _buildSafeNetworkImage(String? url, {required String placeholderAsset}) {
  if (_isInvalidImagePath(url)) {
    return _buildSafeAssetImage(placeholderAsset);
  }
  return Image.network(
    url!,
    width: double.infinity,
    height: double.infinity,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      return _buildSafeAssetImage(placeholderAsset);
    },
    loadingBuilder: (context, child, loadingProgress) {
      if (loadingProgress == null) return child;
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.white,
        ),
      );
    },
  );
}

Widget _buildProductImageFromProduct(Map<String, dynamic> product) {
  final dynamic imagesCandidate =
      product['images'] ??
      product['product_images'] ??
      product['product_images_arr'] ??
      product['image_arr'] ??
      product['product_image_arr'];

  String? filename;
  if (imagesCandidate is List) {
    for (final item in imagesCandidate) {
      if (item is Map) {
        final dynamic v = item['image'] ?? item['file'] ?? item['url'];
        if (v is String && !_isInvalidImagePath(v)) {
          filename = v.trim();
          break;
        }
      } else if (item is String && !_isInvalidImagePath(item)) {
        filename = item.trim();
        break;
      }
    }
  }

  filename ??=
      (product['image'] is String && !_isInvalidImagePath(product['image']))
      ? (product['image'] as String).trim()
      : null;

  if (_isInvalidImagePath(filename)) {
    return _buildSafeAssetImage(AppImages.categoryPlaceholder);
  }

  final String value = filename!;
  final bool isNetwork =
      value.startsWith('http://') || value.startsWith('https://');
  final String url = isNetwork ? value : '${AppApiUrl.imageUrl}$value';
  return _buildSafeNetworkImage(
    url,
    placeholderAsset: AppImages.categoryPlaceholder,
  );
}

bool _isInvalidImagePath(dynamic value) {
  if (value == null) return true;
  if (value is! String) return true;
  final String trimmed = value.trim();
  if (trimmed.isEmpty) return true;
  final String lower = trimmed.toLowerCase();
  return lower == 'na' ||
      lower == 'n/a' ||
      lower == 'null' ||
      lower == 'nil' ||
      lower == 'undefined' ||
      lower == '-';
}
