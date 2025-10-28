import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';
import 'app/utilities/app_constants.dart';
import 'app/utilities/app_languages.dart';
import 'app/utilities/app_routes.dart';
import 'app/utilities/app_bottom_bar.dart';
import 'app/utilities/app_version.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppVersion.initialize();
  OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
  OneSignal.initialize(AppConstants.oneSignalId);

  // Request notification permission
  OneSignal.Notifications.requestPermission(true);

  // Set up notification event listeners
  _setupNotificationListeners();

  await MyApp()._fetchOneSignalIds();
  runApp(const MyApp());
}

void _setupNotificationListeners() {
  // Listen for notification clicks
  OneSignal.Notifications.addClickListener((event) {
    print('Notification clicked: ${event.notification}');
    // Handle notification click here
    // You can navigate to specific screens based on notification data
    _handleNotificationClick(event.notification);
  });

  // Listen for notification received (foreground)
  OneSignal.Notifications.addForegroundWillDisplayListener((event) {
    print('Notification received in foreground: ${event.notification}');
    // Display the notification even when app is in foreground
    event.preventDefault();
    event.notification.display();

    // Refresh notifications in the app
    _refreshNotifications();
  });

  // Listen for notification permission changes
  OneSignal.Notifications.addPermissionObserver((state) {
    print('Notification permission changed: $state');
  });

  // Listen for subscription changes
  OneSignal.User.pushSubscription.addObserver((state) {
    print('Push subscription state changed: $state');
  });
}

void _handleNotificationClick(OSNotification notification) {
  // Handle notification click - you can navigate to specific screens
  // based on the notification data
  print('Handling notification click: ${notification.notificationId}');

  // Example: Navigate to notifications screen
  // You can add navigation logic here based on notification data
}

void _refreshNotifications() {
  // This will be called when a notification is received
  // You can trigger a refresh of your notification provider here
  print('Refreshing notifications due to new push notification');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => BottomBarProvider(),
      child: MaterialApp(
        title: AppLanguages.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E88E5)),
          useMaterial3: true,
        ),
        initialRoute: AppRoutes.initialRoute,
        routes: AppRoutes.routes,
        onUnknownRoute: (settings) {
          return MaterialPageRoute(
            builder: (context) => AppRoutes.routes[AppRoutes.splash]!(context),
          );
        },
      ),
    );
  }

  Future<void> _fetchOneSignalIds() async {
    try {
      final String? oneSignalUserId = await OneSignal.User.getOnesignalId();
      final String? pushId = OneSignal.User.pushSubscription.id;
      AppConstants.playerId = pushId ?? oneSignalUserId ?? '';
      // ignore: avoid_print
      print('OneSignal Player/Push ID: ${AppConstants.playerId}');

      OneSignal.User.pushSubscription.addObserver((state) {
        final String? newId = state.current.id;
        if (newId != null && newId.isNotEmpty) {
          AppConstants.playerId = newId;
          // ignore: avoid_print
          print('OneSignal Player/Push ID updated: $newId');
        }
      });
    } catch (e) {
      // ignore: avoid_print
      print('Failed to fetch OneSignal IDs: $e');
    }
  }
}
