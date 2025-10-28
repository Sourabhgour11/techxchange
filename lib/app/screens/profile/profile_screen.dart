import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../providers/profile_provider.dart';
import '../../utilities/app_api_url.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_exit_popup.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_bottom_bar.dart';
import '../../utilities/app_localstorage.dart';
import '../../utilities/app_routes.dart';
import '../../utilities/app_signout_popup.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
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
        create: (context) => ProfileProvider(),
        child: Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          appBar: _buildAppBar(),
          body: Consumer<ProfileProvider>(
            builder: (context, profileProvider, child) {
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
                            _buildProfileHeader(),
                            const SizedBox(height: 20),
                            _buildProfileMenu(),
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
                currentIndex: 3, // Profile index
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
        'Profile',
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.whiteColor,
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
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
          FutureBuilder(
            future: AppLocalStorage.getUserData(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                // Show shimmer while loading
                return Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(40),
                    ),
                  ),
                );
              }

              if (snapshot.connectionState == ConnectionState.done) {
                if (snapshot.data == null || snapshot.data == '') {
                  return Icon(
                    Icons.person_outline,
                    size: 50,
                    color: AppColors.primaryColor,
                  );
                }

                final userData = jsonDecode(snapshot.data ?? '{}');
                final userImage = userData['userDataArray']?['image'];

                if (userImage != null && userImage.isNotEmpty) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    child: Image.network(
                      AppApiUrl.imageUrl + userImage,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        // Shimmer while image loading
                        return Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(40),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.person_outline,
                          size: 50,
                          color: AppColors.primaryColor,
                        );
                      },
                    ),
                  );
                } else {
                  return Icon(
                    Icons.person_outline,
                    size: 40,
                    color: AppColors.primaryColor,
                  );
                }
              }

              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Profile',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF212121),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Manage your account settings and preferences',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 16,
              color: const Color(0xFF616161),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildProfileMenu() {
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
          // User Information Section
          _buildSectionTitle('User Information'),
          _buildMenuItem(
            icon: Icons.edit_outlined,
            title: 'Edit Profile',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.editProfile);
            },
          ),

          const Divider(),

          // Account & Security Section
          _buildSectionTitle('Account & Security'),
          _buildMenuItem(
            icon: Icons.lock_outline,
            title: 'Change Password',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.changePassword);
            },
          ),
          _buildMenuItem(
            icon: Icons.contact_support_outlined,
            title: 'Contact Us',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.contactUs);
            },
          ),

          const Divider(),

          // Support & Information Section
          _buildSectionTitle('Support & Information'),
          _buildMenuItem(
            icon: Icons.app_registration_outlined,
            title: 'About TechXChange',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.aboutTechXchange);
            },
          ),
          _buildMenuItem(
            icon: Icons.help_outline,
            title: 'Terms & Conditions',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.termsAndConditions);
            },
          ),
          _buildMenuItem(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.privacyPolicy);
            },
          ),
          _buildMenuItem(
            icon: Icons.info_outline,
            title: 'Help & Support',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.helpAndSupport);
            },
          ),

          _buildMenuItem(
            icon: Icons.share_outlined,
            title: 'Share App',
            onTap: () {
              // TODO: Share App
            },
          ),

          const Divider(),

          // Account Actions Section
          _buildSectionTitle('Account Actions'),
          _buildMenuItem(
            icon: Icons.delete_outlined,
            title: 'Delete Account',
            isDestructive: true,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.deleteAccount);
            },
          ),
          _buildMenuItem(
            icon: Icons.logout_outlined,
            title: 'Sign Out',
            isDestructive: true,
            onTap: () {
              AppSignOutPopup.handleSignOut(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          Container(
            height: 1,
            width: 20,
            color: AppColors.primaryColor.withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: isDestructive
            ? const Color(0xFFF44336)
            : const Color(0xFF616161),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 16,
          color: isDestructive
              ? const Color(0xFFF44336)
              : const Color(0xFF212121),
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: const Color(0xFF9E9E9E),
      ),
      onTap: onTap,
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
