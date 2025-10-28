import 'package:package_info_plus/package_info_plus.dart';

class AppVersion {
  static String _version = '1.0.0';
  static String _buildNumber = '1';
  static String _appName = 'TechXChange';
  static bool _isInitialized = false;

  // Getters
  static String get version => _version;
  static String get buildNumber => _buildNumber;
  static String get appName => _appName;
  static String get fullVersion => '$_appName v$_version ($_buildNumber)';
  static String get shortVersion => 'v$_version';
  static bool get isInitialized => _isInitialized;

  // Initialize app version information
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      _version = packageInfo.version;
      _buildNumber = packageInfo.buildNumber;
      _appName = packageInfo.appName;
      _isInitialized = true;
    } catch (e) {
      // Fallback to default values if package_info_plus fails
      _version = '1.0.0';
      _buildNumber = '1';
      _appName = 'TechXChange';
      _isInitialized = true;
    }
  }

  // Get version info as a map
  static Map<String, String> getVersionInfo() {
    return {
      'appName': _appName,
      'version': _version,
      'buildNumber': _buildNumber,
      'fullVersion': fullVersion,
      'shortVersion': shortVersion,
    };
  }

  // Get app info for display
  static Map<String, String> getAppInfo() {
    return {
      'appName': _appName,
      'version': _version,
      'buildNumber': _buildNumber,
      'fullVersion': fullVersion,
      'shortVersion': shortVersion,
      'platform': _getPlatformName(),
    };
  }

  static String _getPlatformName() {
    // This will be determined by the actual platform at runtime
    return 'Flutter';
  }
}
