import 'package:TechXChange/app/providers/forgot_otp_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_details_provider.dart';
import '../screens/forgot password/forgot_password_screen.dart';
import '../screens/profile/terms & condition/terms_and_condition.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/login/login_screen.dart';
import '../screens/register/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/add product/add_product_screen.dart';
import '../screens/category/category_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/product details/product_details_screen.dart';
import '../screens/notifications/notification_screen.dart';
import '../screens/otp/otp_screen.dart';
import '../screens/profile/edit profile/edit_profile_screen.dart';
import '../screens/profile/change password/change_password_screen.dart';
import '../screens/profile/app version/app_version_screen.dart';
import '../screens/profile/privacy policy/privacy_policy_screen.dart';
import '../screens/profile/help & support/help_and_support_screen.dart';
import '../screens/profile/contact us/contact_us_screen.dart';
import '../screens/profile/about techxchange/about_techxchange_screen.dart';
import '../screens/category/sub category/sub_category.dart';
import '../screens/subscription/subscriptions_screen.dart';
import '../screens/subscription/subscription details/subscription_details.dart';
import '../screens/profile/delete account/delete_account_screen.dart';
import '../screens/my products/my_products.dart';
import '../screens/edit product/edit_product.dart';
import '../screens/reset password/reset_password_screen.dart';
import '../providers/register_provider.dart';
import '../providers/my_products_provider.dart';
import '../providers/otp_provider.dart';
import '../providers/subscription_provider.dart';
import '../providers/add_product_provider.dart';

class AppRoutes {
  // Route paths
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgotPassword';
  static const String forgotOtp = '/forgotOtp';
  static const String resetPassword = '/resetPassword';
  static const String verifyOTP = '/verifyOTP';
  static const String home = '/home';
  static const String addProduct = '/addProduct';
  static const String profile = '/profile';
  static const String category = '/category';
  static const String productDetails = '/productDetails';
  static const String notifications = '/notifications';
  static const String editProfile = '/editProfile';
  static const String changePassword = '/changePassword';
  static const String appVersion = '/appVersion';
  static const String privacyPolicy = '/privacyPolicy';
  static const String helpAndSupport = '/helpAndSupport';
  static const String contactUs = '/contactUs';
  static const String aboutTechXchange = '/aboutTechXchange';
  static const String termsAndConditions = '/termsAndConditions';
  static const String subCategory = '/subCategory';
  static const String subscription = '/subscription';
  static const String subscriptionDetails = '/subscriptionDetails';
  static const String deleteAccount = '/deleteAccount';
  static const String myProducts = '/myProducts';
  static const String editProduct = '/editProduct';
  static const String menu = '/menu';
  static const String settings = '/settings';
  static const String logout = '/logout';

  // Route definitions
  static Map<String, WidgetBuilder> get routes => {
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    register: (context) => ChangeNotifierProvider(
      create: (context) => RegisterProvider(context),
      child: const RegisterScreen(),
    ),
    home: (context) => const HomeScreen(),
    addProduct: (context) => const AddProductScreen(),
    profile: (context) => const ProfileScreen(),
    category: (context) => const CategoryScreen(),
    notifications: (context) => const NotificationScreen(),
    editProfile: (context) => const EditProfileScreen(),
    changePassword: (context) => const ChangePasswordScreen(),
    appVersion: (context) => const AppVersionScreen(),
    privacyPolicy: (context) => const PrivacyPolicyScreen(),
    helpAndSupport: (context) => const HelpAndSupportScreen(),
    contactUs: (context) => const ContactUsScreen(),
    aboutTechXchange: (context) => const AboutTechXchangeScreen(),
    termsAndConditions: (context) => const TermsAndConditionsScreen(),
    productDetails: (context) {
      final product =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

      return ChangeNotifierProvider<ProductDetailsProvider>(
        create: (_) => ProductDetailsProvider(),
        child: ProductDetailsScreen(product: product ?? {}),
      );
    },

    subCategory: (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      return SubCategoryScreen(
        categoryName: args?['categoryName'] ?? 'Category',
        categoryImage: args?['categoryImage'] ?? 'Category',
        categoryId: args?['categoryId'] ?? '0',
      );
    },
    subscription: (context) => const SubscriptionsScreen(),
    subscriptionDetails: (context) => ChangeNotifierProvider(
      create: (context) => SubscriptionProvider(),
      child: const SubscriptionDetailsScreen(),
    ),
    deleteAccount: (context) => const DeleteAccountScreen(),
    myProducts: (context) => ChangeNotifierProvider(
      create: (context) => MyProductsProvider(),
      child: const MyProductsScreen(),
    ),
    editProduct: (context) {
      final product =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      return ChangeNotifierProvider<AddProductProvider>(
        create: (context) => AddProductProvider(),
        child: EditProductScreen(product: product ?? {}),
      );
    },
    resetPassword: (context) => const ResetPasswordScreen(),
    forgotPassword: (context) => const ForgotPasswordScreen(),
    forgotOtp: (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      return ChangeNotifierProvider(
        create: (context) => ForgotOtpProvider()
          ..setEmailAndType(args?['email'] ?? '', args?['otpType'] ?? 'email'),
        child: OtpScreen(
          email: args?['email'] ?? '',
          otpType: args?['otpType'] ?? 'email',
        ),
      );
    },
    verifyOTP: (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      return ChangeNotifierProvider(
        create: (context) => OtpProvider()
          ..setEmailAndType(args?['email'] ?? '', args?['otpType'] ?? 'email'),
        child: OtpScreen(
          email: args?['email'] ?? '',
          otpType: args?['otpType'] ?? 'email',
        ),
      );
    },
  };

  // Initial route

  static const String initialRoute = splash;
}
