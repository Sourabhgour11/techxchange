class AppApiUrl {
  static const String baseUrl = 'http://winkdic.com/2025/B2B/server';
  static const String imageUrl = '$baseUrl/images/';

  static const String mapIpiKey = 'AIzaSyDQJC-cQjiKA_M_YCJbbefHMLCzBwzp1zs';

  static const String login = '$baseUrl/login';
  static const String getCategory = '$baseUrl/get_category';
  static const String addCategory = '$baseUrl/add_category_for_user';
  static const String getBrand = '$baseUrl/get_brand';
  static const String addBrand = '$baseUrl/add_user_brand';
  static const String signUp = '$baseUrl/sign_up';
  static const String otpVerify = '$baseUrl/otp_verify';
  static const String resendOtp = '$baseUrl/resend_otp';

  static const String getSubscription = '$baseUrl/get_userside_subscriptions';
  static const String addSubscription = '$baseUrl/purchase_subscription';
  static const String addProduct = '$baseUrl/add_product';
  static const String getCurrentSubscription = '$baseUrl/get_my_subscription';
  static const String cancleSubscription = "$baseUrl/cancle_subscription";
  static const String getHomePageData = '$baseUrl/get_home_page_api';
  static const String getProductCategoryWise =
      '$baseUrl/get_product_category_wise';
  static const String getproductDetails = "$baseUrl/get_product_details_user";
  static const String viewProduct = "$baseUrl/product_view";
  static const String viewUser = "$baseUrl/user_view";
  static const String likeUnlike = "$baseUrl/like_unlike_product";
  static const String forgotPassword = "$baseUrl/forgot_password";
  static const String forgotOtpVerify = "$baseUrl/forgot_password_otp_verify";
  static const String forgotResendOtp = "$baseUrl/forgot_password_resend_otp";
  static const String createNewForgotPassword =
      "$baseUrl/create_new_forgot_password";
  static const String editProfile = "$baseUrl/edit_profile";
  static const String getMyProduct = "$baseUrl/get_my_product";
  static const String editProduct = "$baseUrl/edit_product";
  static const String deleteProduct = "$baseUrl/delete_product";
  static const String deleteImage = "$baseUrl/delete_product_image";

  static const String deleteAccount = "$baseUrl/delete_account";
  static const String changePassword = "$baseUrl/change_password";

  //-------------------------------- Profile Api's --------------------------------
  static const String getAllContent = "$baseUrl/get_content";
  static const String contactUs = "$baseUrl/contact_us";
  static const String getNotifications = "$baseUrl/get_notification";
  static const String deleteNotification =
      "$baseUrl/delete_single_notification";
  static const String deleteAllNotification =
      "$baseUrl/delete_all_notification";
}
