import 'dart:convert';

import 'package:TechXChange/app/utilities/app_localstorage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../model/app_check_api_status.dart';
import '../../utilities/app_api_url.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_constants.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_Images.dart';
import '../../utilities/app_languages.dart';
import '../../utilities/app_routes.dart';
import '../../utilities/app_snackbar.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _backgroundController;
  late AnimationController _fadeController;

  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoOpacityAnimation;
  late Animation<double> _textSlideAnimation;
  late Animation<double> _textOpacityAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimationSequence();
  }

  void _initializeAnimations() {
    // Logo animation controller
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Text animation controller
    _textController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Background animation controller
    _backgroundController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Fade animation controller
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    // Logo animations
    _logoScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    _logoOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
      ),
    );

    // Text animations
    _textSlideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
    );

    _textOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeIn),
      ),
    );

    // Fade animation
    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
  }

  void _startAnimationSequence() async {
    // Start background animation
    _backgroundController.forward();

    // Wait a bit then start logo animation
    await Future.delayed(const Duration(milliseconds: 300));
    _logoController.forward();

    // Wait for logo animation to complete, then start text animation
    await Future.delayed(const Duration(milliseconds: 800));
    _textController.forward();

    // Wait for all animations to complete, then navigate
    await Future.delayed(const Duration(milliseconds: 2000));

    // Start fade out animation
    _fadeController.forward();
    _checkAutoLogin();
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _backgroundController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Set status bar style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _logoController,
          _textController,
          _backgroundController,
          _fadeController,
        ]),
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(gradient: AppConstants.gradientColors),
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 2),

                    // Logo section
                    FadeTransition(
                      opacity: _logoOpacityAnimation,
                      child: ScaleTransition(
                        scale: _logoScaleAnimation,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.rectangle,
                            boxShadow: [
                              BoxShadow(
                                // ignore: deprecated_member_use
                                color: const Color(0xFF1E88E5).withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ClipRect(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                shape: BoxShape.rectangle,
                                color: AppColors.whiteColor,
                              ),
                              child: Center(
                                child: Image.asset(
                                  AppImages.logo,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // App name and tagline
                    SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.5),
                        end: Offset.zero,
                      ).animate(_textSlideAnimation),
                      child: FadeTransition(
                        opacity: _textOpacityAnimation,
                        child: Column(
                          children: [
                            Text(
                              AppLanguages.appName,
                              style: TextStyle(
                                fontFamily: AppFonts.fontFamily,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textColor,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppLanguages.appTagline,
                              style: TextStyle(
                                fontFamily: AppFonts.fontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: AppColors.blackColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(flex: 2),

                    // Loading indicator
                    FadeTransition(
                      opacity: _textOpacityAnimation,
                      child: Column(
                        children: [
                          SizedBox(
                            width: 30,
                            height: 30,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            AppLanguages.loading,
                            style: TextStyle(
                              fontFamily: AppFonts.fontFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.greyColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<bool> _checkAutoLogin() async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      final password = preferences.getString('password');

      // If no password saved, go to login
      if (password == null || password.isEmpty) {
        _navigateToLogin();
        return false;
      }

      final String raw = await AppLocalStorage.getUserData();
      if (raw.isEmpty) {
        _navigateToLogin();
        return false;
      }

      final dynamic userData = jsonDecode(raw);
      final dynamic userDetails = userData['userDataArray'];

      // If no user details saved, go to login
      if (userDetails == null || userDetails['email'] == null) {
        _navigateToLogin();
        return false;
      }

      final email = userDetails['email'].toString();
      final bool status = await login(email, password);

      if (status) {
        _navigateToHome();
        return true;
      } else {
        _navigateToLogin();
        return false;
      }
    } catch (e) {
      print("Exception in autoLogin: $e");
      _navigateToLogin();
      return false;
    }
  }

  void _navigateToHome() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
        (route) => false,
      );
    });
  }

  void _navigateToLogin() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    });
  }

  Future<bool> login(email, password) async {
    try {
      // Prepare login data
      final loginData = {
        'email': email,
        'password': password,
        'device_type': AppConstants.deviceType,
        'player_id': AppConstants.playerId,
      };

      // Make API call
      final response = await http.post(
        Uri.parse(AppApiUrl.login),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(loginData),
      );

      // Check if response is successful using AppCheckApiStatus
      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);
        print('Response data: $responseData');
        if (responseData['success'] == true) {
          if (responseData['userDataArray']['approve_status'] == 1) {
            print('Login successful');

            await AppLocalStorage.setUserData(jsonEncode(responseData));
            // Store the raw token string (do not JSON-encode it)
            final dynamic tokenValue = responseData['token'];
            await AppLocalStorage.setUserToken(tokenValue?.toString() ?? '');
            await AppLocalStorage.setUserSubscriptionStatus(
              responseData['userDataArray']['subscription_status'] ?? 0,
            );
            print(
              'Subscription status Stored in local storage: ${responseData['userDataArray']['subscription_status']}',
            );
            AppConstants.isSubscribed =
                responseData['userDataArray']['subscription_status'] ?? 0;
            print(
              'Subscription status Stored in AppConstants: ${AppConstants.isSubscribed}',
            );

            if (AppConstants.isSubscribed == 1) {
              await AppLocalStorage.setUserSubscriptionDetails(
                jsonEncode(
                  responseData['userDataArray']['user_subsciption_data'],
                ),
              );
            }

            var userAddedProductCount =
                responseData['userDataArray']['user_added_product_count'];

            print('User added product count: $userAddedProductCount');

            await AppLocalStorage.setUserProductLimit(
              userAddedProductCount.toString(),
            );
            print(
              'User added product count stored in local storage: ${jsonEncode(userAddedProductCount)}',
            );

            print('User token stored');
            SharedPreferences preferences =
                await SharedPreferences.getInstance();
            preferences.setString('password', password);

            return true;
          } else {
            return false;
          }
        } else {
          print('Login failed 125');
          return false;
        }

        // Store user data
      } else {
        print('Login failed 156: ${response.body}');

        return false;
      }
    } catch (e) {
      print('Login failed 162: $e');

      AppSnackbar.showError(
        context,
        message: 'Network error. Please check your connection.',
      );

      return false;
    }
  }
}
