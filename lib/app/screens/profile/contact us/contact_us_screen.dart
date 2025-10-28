import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../providers/contact_us_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../utilities/app_colors.dart';
import '../../../utilities/app_fonts.dart';
import '../../../utilities/app_localstorage.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isLoadingContactInfo = true;
  String _contactInfo = '';
  String _userName = '';
  String _userEmail = '';

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadUserData();
    _loadContactInfo();
  }

  void _loadUserData() async {
    try {
      final userDataString = await AppLocalStorage.getUserData();
      if (userDataString.isNotEmpty) {
        final userData = jsonDecode(userDataString);
        final userDetails = userData['userDataArray'];

        setState(() {
          _userName = userDetails['ownername']?.toString() ?? '';
          _userEmail = userDetails['email']?.toString() ?? '';
        });

        print("Loaded user data - Name: $_userName, Email: $_userEmail");
      }
    } catch (e) {
      print("Error loading user data: $e");
    }
  }

  void _loadContactInfo() async {
    try {
      // Create a temporary ProfileProvider to fetch content
      final profileProvider = ProfileProvider();
      await profileProvider.getAllContent();

      if (mounted) {
        final contactUsUrl = profileProvider.contactUsUrl;
        print("Contact Us Url : $contactUsUrl");

        if (contactUsUrl.isNotEmpty) {
          // Fetch content directly from the URL
          await _fetchContactContent(contactUsUrl);
        } else {
          print("Contact Us Url is not available.");
          setState(() {
            _isLoadingContactInfo = false;
          });
        }
      }
    } catch (e) {
      print("Error loading contact info: $e");
      if (mounted) {
        setState(() {
          _isLoadingContactInfo = false;
        });
      }
    }
  }

  Future<void> _fetchContactContent(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final responseBody = response.body;
        print(
          "Contact content response type: ${response.headers['content-type']}",
        );
        print("Contact content response length: ${responseBody.length}");

        // Check if response is JSON
        if (response.headers['content-type']?.contains('application/json') ==
            true) {
          try {
            final data = jsonDecode(responseBody);
            print("JSON response: $data");

            if (data is Map<String, dynamic> && data.containsKey('content')) {
              setState(() {
                _contactInfo = data['content'] ?? '';
                _isLoadingContactInfo = false;
              });
              print("Extracted contact info from JSON: $_contactInfo");
              return;
            }
          } catch (jsonError) {
            print("JSON parsing failed: $jsonError");
          }
        }

        // If not JSON or JSON parsing failed, try to extract from HTML
        print("Attempting to extract content from HTML response");
        final extractedContent = _extractContentFromHtml(responseBody);

        if (extractedContent.isNotEmpty) {
          setState(() {
            _contactInfo = extractedContent;
            _isLoadingContactInfo = false;
          });
          print("Extracted contact info from HTML: $_contactInfo");
        } else {
          print("No content found in HTML response, using fallback");
          // Use fallback contact information
          setState(() {
            _contactInfo =
                'Email : info@mailinator.com\nPhone : +917123456789\nWebsite : http://techxchange.com\nAddress : 123 Tech Street, Digital City, DC 12345\n';
            _isLoadingContactInfo = false;
          });
        }
      } else {
        print("Failed to fetch contact content: ${response.statusCode}");
        setState(() {
          _isLoadingContactInfo = false;
        });
      }
    } catch (e) {
      print("Error fetching contact content: $e");
      setState(() {
        _isLoadingContactInfo = false;
      });
    }
  }

  String _extractContentFromHtml(String html) {
    try {
      // Look for JSON data in script tags or data attributes
      final scriptPattern = RegExp(
        r'<script[^>]*>(.*?)</script>',
        dotAll: true,
      );
      final matches = scriptPattern.allMatches(html);

      for (final match in matches) {
        final scriptContent = match.group(1) ?? '';
        if (scriptContent.contains('content') &&
            scriptContent.contains('Email')) {
          // Try to extract JSON from script
          final jsonPattern = RegExp(r'\{[^}]*"content"[^}]*\}');
          final jsonMatch = jsonPattern.firstMatch(scriptContent);
          if (jsonMatch != null) {
            try {
              final data = jsonDecode(jsonMatch.group(0)!);
              if (data is Map<String, dynamic> && data.containsKey('content')) {
                return data['content'] ?? '';
              }
            } catch (e) {
              print("Failed to parse JSON from script: $e");
            }
          }
        }
      }

      // Look for contact information in the HTML body
      final bodyPattern = RegExp(r'<body[^>]*>(.*?)</body>', dotAll: true);
      final bodyMatch = bodyPattern.firstMatch(html);
      if (bodyMatch != null) {
        final bodyContent = bodyMatch.group(1) ?? '';

        // Remove HTML tags and extract text
        final textContent = bodyContent
            .replaceAll(RegExp(r'<[^>]*>'), '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();

        // Look for contact information pattern
        if (textContent.contains('Email') && textContent.contains('Phone')) {
          // Extract the contact information section
          final contactPattern = RegExp(
            r'Email\s*:.*?(?=\n\n|\Z)',
            dotAll: true,
          );
          final contactMatch = contactPattern.firstMatch(textContent);
          if (contactMatch != null) {
            return contactMatch.group(0)!.trim();
          }
        }
      }

      // Fallback: look for any text that contains contact information
      final contactPattern = RegExp(
        r'Email\s*:.*?Address\s*:.*?(?=\n|$)',
        dotAll: true,
      );
      final contactMatch = contactPattern.firstMatch(html);
      if (contactMatch != null) {
        return contactMatch.group(0)!.trim();
      }
    } catch (e) {
      print("Error extracting content from HTML: $e");
    }

    return '';
  }

  String _extractValue(String line, String type) {
    // Handle different formats: "Email : value", "Email: value", "Email-value", etc.
    final patterns = [
      RegExp('$type\\s*:\\s*(.+)', caseSensitive: false),
      RegExp('$type\\s*-\\s*(.+)', caseSensitive: false),
    ];

    for (var pattern in patterns) {
      final match = pattern.firstMatch(line);
      if (match != null && match.group(1) != null) {
        return match.group(1)!.trim();
      }
    }

    // Fallback to simple split method
    if (line.contains(':')) {
      final parts = line.split(':');
      if (parts.length > 1) {
        return parts.sublist(1).join(':').trim();
      }
    }

    return '';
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
    return ChangeNotifierProvider(
      create: (context) => ContactUsProvider(),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: _buildAppBar(),
        body: Consumer<ContactUsProvider>(
          builder: (context, contactUsProvider, child) {
            // Set user data in provider when it's available
            if (_userName.isNotEmpty &&
                _userEmail.isNotEmpty &&
                (contactUsProvider.userName.isEmpty ||
                    contactUsProvider.userEmail.isEmpty)) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                contactUsProvider.setUserData(_userName, _userEmail);
                print(
                  "Provider updated with user data - Name: $_userName, Email: $_userEmail",
                );
              });
            }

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
                          _buildHeader(),
                          const SizedBox(height: 30),
                          _buildContactForm(contactUsProvider),
                          const SizedBox(height: 30),
                          _buildContactInfo(),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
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
        'Contact Us',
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
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Icon(
              Icons.contact_mail_outlined,
              size: 40,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Get in Touch',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'We\'d love to hear from you. Send us a message and we\'ll respond as soon as possible.',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 16,
              color: AppColors.textSecondaryColor,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildContactForm(ContactUsProvider contactUsProvider) {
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
      child: Form(
        key: contactUsProvider.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Send us a Message',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 20),
            _buildReadOnlyField(
              label: 'Full Name',
              value: _userName.isNotEmpty ? _userName : 'Loading...',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            _buildReadOnlyField(
              label: 'Email Address',
              value: _userEmail.isNotEmpty ? _userEmail : 'Loading...',
              icon: Icons.email_outlined,
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: contactUsProvider.messageController,
              label: 'Message',
              hint: 'Tell us how we can help you...',
              icon: Icons.message_outlined,
              maxLines: 5,
              validator: contactUsProvider.validateMessage,
            ),
            const SizedBox(height: 20),

            _buildSubmitButton(contactUsProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.textSecondaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderColor),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primaryColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 16,
                    color: AppColors.textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          style: TextStyle(
            fontFamily: AppFonts.fontFamily,
            fontSize: 16,
            color: AppColors.textColor,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppColors.primaryColor),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.errorColor),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.errorColor, width: 2),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(ContactUsProvider contactUsProvider) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: contactUsProvider.isLoading
            ? null
            : () {
                contactUsProvider.submitContactForm(context);
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: contactUsProvider.isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                'Send Message',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildContactInfo() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Contact Information',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColor,
                ),
              ),
              const Spacer(),
              if (_isLoadingContactInfo)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryColor,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_contactInfo.isNotEmpty) _buildDynamicContactInfo(),
        ],
      ),
    );
  }

  Widget _buildDynamicContactInfo() {
    // Parse the contact information from the extracted text
    print("Raw contact info: $_contactInfo");

    // Handle different line break formats
    String cleanText = _contactInfo
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    final lines = cleanText.split('\n');
    String email = '';
    String phone = '';
    String website = '';
    String address = '';

    for (String line in lines) {
      String trimmedLine = line.trim();
      print("Processing line: '$trimmedLine'");

      if (trimmedLine.toLowerCase().contains('email')) {
        email = _extractValue(trimmedLine, 'email');
        print("Found email: '$email'");
      } else if (trimmedLine.toLowerCase().contains('phone')) {
        phone = _extractValue(trimmedLine, 'phone');
        print("Found phone: '$phone'");
      } else if (trimmedLine.toLowerCase().contains('website')) {
        website = _extractValue(trimmedLine, 'website');
        print("Found website: '$website'");
      } else if (trimmedLine.toLowerCase().contains('address')) {
        address = _extractValue(trimmedLine, 'address');
        print("Found address: '$address'");
      }
    }

    print(
      "Parsed results - Email: '$email', Phone: '$phone', Website: '$website', Address: '$address'",
    );

    // Always show the parsed contact information
    return Column(
      children: [
        if (email.isNotEmpty) _buildContactItem(Icons.email, 'Email', email),
        if (phone.isNotEmpty) _buildContactItem(Icons.phone, 'Phone', phone),
        if (website.isNotEmpty)
          _buildContactItem(Icons.language, 'Website', website),
        if (address.isNotEmpty)
          _buildContactItem(Icons.location_on, 'Address', address),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.primaryColor, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _contactInfo.contains('info@mailinator.com') &&
                          _contactInfo.contains('+917123456789')
                      ? 'Using fallback contact information'
                      : 'Information loaded from server',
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
    );
  }

  Widget _buildContactItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: AppColors.primaryColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 12,
                    color: AppColors.textSecondaryColor,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: AppFonts.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
