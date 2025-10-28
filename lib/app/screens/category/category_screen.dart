import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../providers/category_provider.dart';
import '../../utilities/app_Images.dart';
import '../../utilities/app_api_url.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_constants.dart';
import '../../utilities/app_exit_popup.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_bottom_bar.dart';
import '../../utilities/app_routes.dart';
import '../../widgets/subscription.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen>
    with TickerProviderStateMixin, ExitPopupMixin {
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
    return wrapWithExitPopup(
      ChangeNotifierProvider(
        create: (context) => CategoryProvider(),
        child: Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          appBar: _buildAppBar(),
          body: Consumer<CategoryProvider>(
            builder: (context, categoryProvider, child) {
              return AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: RefreshIndicator(
                        onRefresh: () async {
                          await categoryProvider.refreshData();
                        },
                        child: Column(
                          children: [
                            const SizedBox(height: 20),
                            _buildSearchBar(categoryProvider),
                            const SizedBox(height: 10),
                            AppConstants.isSubscribed == 0
                                ? buildSubscriptionState(context)
                                : Expanded(
                                    // flex: 1,
                                    child: _buildCategoriesContent(
                                      categoryProvider,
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
                currentIndex: 1,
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
        'Categories',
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

  Widget _buildSearchBar(CategoryProvider categoryProvider) {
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
        controller: categoryProvider.searchController,
        onChanged: (value) => categoryProvider.searchCategories(value),
        decoration: InputDecoration(
          hintText: categoryProvider.isListening
              ? 'Listening... ${categoryProvider.lastWords}'
              : 'Search categories...',
          hintStyle: TextStyle(
            fontFamily: AppFonts.fontFamily,
            color: categoryProvider.isListening
                ? AppColors.primaryColor
                : const Color(0xFF9E9E9E),
          ),
          filled: categoryProvider.isListening,
          fillColor: categoryProvider.isListening
              ? Colors.red.withOpacity(0.05)
              : null,
          prefixIcon: Icon(Icons.search, color: AppColors.primaryColor),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Speech to text button - Always show for testing
              Container(
                decoration: BoxDecoration(
                  color: categoryProvider.isListening
                      ? Colors.red.withOpacity(0.1)
                      : AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: IconButton(
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      categoryProvider.isListening ? Icons.mic : Icons.mic_none,
                      key: ValueKey(categoryProvider.isListening),
                      color: categoryProvider.isListening
                          ? Colors.red
                          : AppColors.primaryColor,
                      size: 22,
                    ),
                  ),
                  onPressed: () {
                    if (categoryProvider.speechAvailable) {
                      categoryProvider.toggleListening();
                    } else {
                      // Show a message or try to initialize speech again
                      print('Speech not available. Trying to initialize...');
                      categoryProvider.initSpeech();
                      // Show a snackbar to inform user
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Initializing speech recognition...'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                  tooltip: categoryProvider.speechAvailable
                      ? (categoryProvider.isListening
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
              if (categoryProvider.searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.primaryColor,
                    size: 18,
                  ),
                  onPressed: () {
                    categoryProvider.searchController.clear();
                    categoryProvider.searchCategories("");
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

  Widget _buildCategoriesContent(CategoryProvider categoryProvider) {
    // Show shimmer when loading and no categories are available
    if (categoryProvider.isLoadingCategories &&
        categoryProvider.filteredCategories.isEmpty) {
      return _buildShimmerGrid();
    }

    final filteredCategories = categoryProvider.filteredCategories;

    // Show empty state only when not loading and no categories found
    if (filteredCategories.isEmpty) {
      return _buildEmptyState(categoryProvider);
    }

    return _buildCategoriesGrid(filteredCategories);
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8, // Match the main grid
      ),
      itemCount: 6, // Number of shimmer items
      itemBuilder: (context, index) {
        return _buildShimmerCard();
      },
    );
  }

  Widget _buildShimmerCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 80,
                height: 16,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 60,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(CategoryProvider categoryProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: const Color(0xFF9E9E9E)),
          const SizedBox(height: 16),
          Text(
            'No categories found',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF616161),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            categoryProvider.isLoadingCategories
                ? 'Loading categories...'
                : 'Try searching with different keywords',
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

  Widget _buildCategoriesGrid(List<Map<String, dynamic>> filteredCategories) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.7, // This makes items taller (height > width)
      ),
      itemCount: filteredCategories.length,
      itemBuilder: (context, index) {
        final category = filteredCategories[index];
        return _buildCategoryCard(category, index);
      },
    );
  }

  Widget _buildCategoryCard(Map<String, dynamic> category, int index) {
    print("Category : $category");
    return AnimatedContainer(
      duration: Duration(milliseconds: 300 + (index * 100)),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(
            context,
            AppRoutes.subCategory,
            arguments: {
              'categoryName': category['name'],
              'categoryImage': category['image'],
              'categoryId': category['id'],
            },
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 8,
                spreadRadius: 0,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              // mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child:
                        category['image'] == null ||
                            category['image'].toString().isEmpty
                        ? Image.asset(
                            AppImages.categoryPlaceholder,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.category,
                                size: 32,
                                color: AppColors.primaryColor,
                              );
                            },
                          )
                        : Image.network(
                            AppApiUrl.imageUrl + category['image'],
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Shimmer.fromColors(
                                baseColor: Colors.grey.shade300,
                                highlightColor: Colors.grey.shade100,
                                child: Container(color: Colors.white),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.category,
                                size: 32,
                                color: AppColors.primaryColor,
                              );
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Text(
                    category['name'] ?? '',
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF212121),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                  ),
                ),
              ],
            ),
          ),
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
