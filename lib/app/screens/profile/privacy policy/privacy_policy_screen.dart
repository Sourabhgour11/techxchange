import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../utilities/app_colors.dart';
import '../../../utilities/app_fonts.dart';
import '../../../utilities/app_languages.dart';
import '../../../providers/profile_provider.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late WebViewController _webViewController;
  bool _isLoading = true;
  String _errorMessage = '';
  String _privacyUrl = '';

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeWebView();
    _loadContent();
  }

  void _initializeWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            print("WebView page started loading: $url");
            setState(() {
              _isLoading = true;
              _errorMessage = '';
            });
          },
          onPageFinished: (String url) {
            print("WebView page finished loading: $url");
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            print("WebView error: ${error.description}");
            String errorMessage = 'Failed to load content.';

            if (error.description.contains('ERR_CLEARTEXT_NOT_PERMITTED')) {
              errorMessage =
                  'HTTP connections are not allowed. Please ensure the URL uses HTTPS.';
            } else if (error.description.contains(
              'ERR_INTERNET_DISCONNECTED',
            )) {
              errorMessage =
                  'No internet connection. Please check your network.';
            } else if (error.description.contains('ERR_CONNECTION_REFUSED')) {
              errorMessage = 'Connection refused. Please try again later.';
            } else if (error.description.contains('ERR_NAME_NOT_RESOLVED')) {
              errorMessage = 'Cannot resolve hostname. Please check the URL.';
            }

            setState(() {
              _isLoading = false;
              _errorMessage = errorMessage;
            });
          },
        ),
      );
  }

  void _loadContent() async {
    try {
      // Create a temporary ProfileProvider to fetch content
      final profileProvider = ProfileProvider();
      await profileProvider.getAllContent();

      if (mounted) {
        final privacyUrl = profileProvider.privacyPolicyUrl;
        print("Privacy Url : $privacyUrl");
        setState(() {
          _privacyUrl = privacyUrl;
        });

        if (privacyUrl.isNotEmpty) {
          // Check if URL is HTTPS, if not, show warning
          if (!privacyUrl.startsWith('https://')) {
            print("Warning: URL is not HTTPS: $privacyUrl");
          }

          // Add a small delay to ensure WebView is properly initialized
          await Future.delayed(const Duration(milliseconds: 1000));
          try {
            await _webViewController.loadRequest(Uri.parse(privacyUrl));
          } catch (webViewError) {
            print("WebView loading error: $webViewError");
            setState(() {
              _isLoading = false;
              _errorMessage = 'Failed to load content in WebView.';
            });
          }
        } else {
          print("Privacy Url is not available.");
          setState(() {
            _isLoading = false;
            _errorMessage = 'Privacy Policy content is not available.';
          });
        }
      }
    } catch (e) {
      print("Error loading content: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'Failed to load content. Please check your internet connection.';
        });
      }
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

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(child: _buildContent()),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return Container(
        color: Colors.white,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.primaryColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Loading Privacy Policy...',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 16,
                  color: AppColors.textSecondaryColor,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return _buildErrorState();
    }

    // Show WebView if URL is available, otherwise show static content
    if (_privacyUrl.isNotEmpty) {
      return WebViewWidget(controller: _webViewController);
    } else {
      return _buildFallbackContent();
    }
  }

  Widget _buildErrorState() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.errorColor),
            const SizedBox(height: 16),
            Text(
              'Unable to Load Content',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage,
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 14,
                color: AppColors.textSecondaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadContent,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildPrivacyContent(),
          const SizedBox(height: 20),
          if (_privacyUrl.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'For the most up-to-date Privacy Policy, please visit our website.',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 12,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.primaryColor,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      title: Text(
        'Privacy Policy',
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.whiteColor,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.privacy_tip_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy Policy',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Please read carefully before using our service',
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 12,
                    color: AppColors.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyContent() {
    return Container(
      padding: const EdgeInsets.all(24),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSection(
            '1. Information We Collect',
            'We collect information you provide directly to us, such as when you create an account, make a purchase, or contact us for support. This may include your name, email address, phone number, and payment information.',
          ),
          _buildSection(
            '2. How We Use Your Information',
            'We use the information we collect to provide, maintain, and improve our services, process transactions, send you technical notices and support messages, and communicate with you about products, services, and promotional offers.',
          ),
          _buildSection(
            '3. Information Sharing',
            'We do not sell, trade, or otherwise transfer your personal information to third parties without your consent, except as described in this privacy policy. We may share your information with trusted third parties who assist us in operating our website and conducting our business.',
          ),
          _buildSection(
            '4. Data Security',
            'We implement appropriate security measures to protect your personal information against unauthorized access, alteration, disclosure, or destruction. However, no method of transmission over the internet is 100% secure.',
          ),
          _buildSection(
            '5. Cookies and Tracking',
            'We use cookies and similar tracking technologies to enhance your experience on our platform, analyze usage patterns, and personalize content and advertisements.',
          ),
          _buildSection(
            '6. Your Rights',
            'You have the right to access, update, or delete your personal information. You may also opt out of certain communications from us. Contact us if you wish to exercise these rights.',
          ),
          _buildSection(
            '7. Children\'s Privacy',
            'Our services are not intended for children under 13 years of age. We do not knowingly collect personal information from children under 13.',
          ),
          _buildSection(
            '8. Changes to This Policy',
            'We may update this privacy policy from time to time. We will notify you of any changes by posting the new policy on this page and updating the "Last updated" date.',
          ),
          _buildSection(
            '9. Contact Us',
            'If you have any questions about this privacy policy, please contact us at ${AppLanguages.appEmail} or ${AppLanguages.appPhone}.',
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 14,
              color: AppColors.textSecondaryColor,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
