import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utilities/app_api_url.dart';
import '../utilities/app_localstorage.dart';
import '../model/app_check_api_status.dart';

class NotificationProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = false;
  int _unreadCount = 0;

  // Getters
  List<Map<String, dynamic>> get notifications => _notifications;
  bool get isLoading => _isLoading;
  int get unreadCount => _unreadCount;

  NotificationProvider() {
    _loadNotifications();
  }

  // Load notifications from API
  Future<void> _loadNotifications() async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await AppLocalStorage.getUserToken();
      print("Get Notifications API Calling...........");

      // Get user_id from local storage
      final userDataString = await AppLocalStorage.getUserData();
      if (userDataString.isEmpty) {
        print("User data not found for notifications API");
        _notifications = [];
        _isLoading = false;
        notifyListeners();
        return;
      }

      final userData = jsonDecode(userDataString);
      final userDetails = userData['userDataArray'];
      final userId = userDetails['user_id']?.toString() ?? '';

      if (userId.isEmpty) {
        print("User ID not found for notifications API");
        _notifications = [];
        _isLoading = false;
        notifyListeners();
        return;
      }

      print("User ID for notifications: $userId");

      final response = await http.get(
        Uri.parse('${AppApiUrl.getNotifications}?user_id=$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("Notifications API Status Code: ${response.statusCode}");
      print("Notifications API Response: ${response.body}");

      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          if (responseData['notification_arr'] != null) {
            final List<dynamic> notificationArray =
                responseData['notification_arr'];

            _notifications = notificationArray.map((notification) {
              return _mapApiNotificationToLocal(notification);
            }).toList();

            print("Loaded ${_notifications.length} notifications from API");
          } else {
            print("No notification_arr found in response");
            _notifications = [];
          }
        } else {
          print("API returned success: false");
          print("API message: ${responseData['msg']}");
          _notifications = [];
        }
      } else {
        print("Notifications API failed with status: ${response.statusCode}");
        print("Response body: ${response.body}");
        _notifications = [];
      }
    } catch (e) {
      print("Error loading notifications: $e");
      _notifications = [];
    } finally {
      _updateUnreadCount();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Map API notification data to local format
  Map<String, dynamic> _mapApiNotificationToLocal(
    Map<String, dynamic> apiNotification,
  ) {
    // Determine icon and color based on action type
    IconData icon;
    Color color;

    switch (apiNotification['action']?.toString().toLowerCase()) {
      case 'signup':
        icon = Icons.person_add_outlined;
        color = const Color(0xFF4CAF50);
        break;
      case 'review':
        icon = Icons.star_outline;
        color = const Color(0xFFFFC107);
        break;
      case 'product':
        icon = Icons.inventory_outlined;
        color = const Color(0xFF2196F3);
        break;
      case 'order':
        icon = Icons.shopping_cart_outlined;
        color = const Color(0xFF9C27B0);
        break;
      case 'message':
        icon = Icons.message_outlined;
        color = const Color(0xFF00BCD4);
        break;
      default:
        icon = Icons.notifications_outlined;
        color = const Color(0xFF757575);
    }

    return {
      'id': apiNotification['notification_message_id']?.toString() ?? '',
      'title': apiNotification['title']?.toString() ?? 'Notification',
      'message': apiNotification['message']?.toString() ?? '',
      'type': apiNotification['action']?.toString() ?? 'general',
      'isRead': (apiNotification['read_status'] ?? 0) == 1,
      'timestamp': _parseDateTime(
        apiNotification['createtime']?.toString() ?? '',
      ),
      'icon': icon,
      'color': color,
      'userImage': apiNotification['user_image']?.toString() ?? '',
      'username': apiNotification['username']?.toString() ?? '',
      'actionId': apiNotification['action_id']?.toString() ?? '',
      'actionJson': apiNotification['action_json']?.toString() ?? '',
      'dateTime': apiNotification['date_time']?.toString() ?? '',
    };
  }

  // Parse datetime string to DateTime object
  DateTime _parseDateTime(String dateTimeString) {
    try {
      // Handle format like "2025-09-29 11:48 AM"
      if (dateTimeString.contains('AM') || dateTimeString.contains('PM')) {
        final parts = dateTimeString.split(' ');
        if (parts.length >= 2) {
          final datePart = parts[0];
          final timePart = parts[1];
          final ampm = parts.length > 2 ? parts[2] : '';

          final dateParts = datePart.split('-');
          if (dateParts.length == 3) {
            final year = int.tryParse(dateParts[0]) ?? DateTime.now().year;
            final month = int.tryParse(dateParts[1]) ?? DateTime.now().month;
            final day = int.tryParse(dateParts[2]) ?? DateTime.now().day;

            final timeParts = timePart.split(':');
            if (timeParts.length >= 2) {
              int hour = int.tryParse(timeParts[0]) ?? 0;
              final minute = int.tryParse(timeParts[1]) ?? 0;

              // Convert to 24-hour format
              if (ampm.toUpperCase() == 'PM' && hour != 12) {
                hour += 12;
              } else if (ampm.toUpperCase() == 'AM' && hour == 12) {
                hour = 0;
              }

              return DateTime(year, month, day, hour, minute);
            }
          }
        }
      }

      // Fallback to current time if parsing fails
      return DateTime.now();
    } catch (e) {
      print("Error parsing datetime: $e");
      return DateTime.now();
    }
  }

  // Mark notification as read
  void markAsRead(String notificationId) {
    print("Attempting to mark notification as read: $notificationId");
    final index = _notifications.indexWhere((n) => n['id'] == notificationId);
    print("Found notification at index: $index");

    if (index != -1) {
      final notification = _notifications[index];
      print(
        "Notification found: ${notification['title']} (ID: ${notification['id']})",
      );
      print("Current read status: ${notification['isRead']}");

      if (!notification['isRead']) {
        _notifications[index]['isRead'] = true;
        print("Marked notification as read");
        _updateUnreadCount();
        notifyListeners();
      } else {
        print("Notification is already read");
      }
    } else {
      print("Notification not found with ID: $notificationId");
    }
  }

  // Mark all notifications as read
  void markAllAsRead() {
    bool hasChanges = false;
    for (var notification in _notifications) {
      if (!notification['isRead']) {
        notification['isRead'] = true;
        hasChanges = true;
      }
    }
    if (hasChanges) {
      _updateUnreadCount();
      notifyListeners();
    }
  }

  // Delete notification
  void deleteNotification(String notificationId) {
    print("Attempting to delete notification with ID: $notificationId");
    print("Current notifications count: ${_notifications.length}");

    final initialCount = _notifications.length;
    _notifications.removeWhere((n) {
      final matches = n['id'] == notificationId;
      if (matches) {
        print("Found notification to delete: ${n['title']} (ID: ${n['id']})");
      }
      return matches;
    });

    final finalCount = _notifications.length;
    print(
      "Notifications after deletion: $finalCount (removed ${initialCount - finalCount})",
    );

    _updateUnreadCount();
    notifyListeners();
  }

  //--------------------------------------------  Delete notification via API --------------------------------------------
  Future<bool> deleteNotificationApi(String notificationId) async {
    print("Deleting notification via API - ID: $notificationId");

    try {
      final token = await AppLocalStorage.getUserToken();
      final userDataString = await AppLocalStorage.getUserData();

      if (userDataString.isEmpty) {
        print("User data not found for delete notification API");
        return false;
      }

      final userData = jsonDecode(userDataString);
      final userDetails = userData['userDataArray'];
      final userId = userDetails['user_id']?.toString() ?? '';

      if (userId.isEmpty) {
        print("User ID not found for delete notification API");
        return false;
      }

      final response = await http.post(
        Uri.parse(AppApiUrl.deleteNotification),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'user_id': userId,
          'notification_message_id': notificationId,
        }),
      );

      print("Delete Notification API Status Code: ${response.statusCode}");
      print("Delete Notification API Response: ${response.body}");

      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          print("Successfully deleted notification via API");
          // Remove from local list
          deleteNotification(notificationId);
          return true;
        } else {
          print("API returned success: false");
          print("API message: ${responseData['msg']}");
          return false;
        }
      } else {
        print(
          "Delete notification API failed with status: ${response.statusCode}",
        );
        print("Response body: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error deleting notification via API: $e");
      return false;
    }
  }

  // Clear all notifications
  void clearAllNotifications() {
    _notifications.clear();
    _unreadCount = 0;
    notifyListeners();
  }

  // Delete all notifications via API
  Future<bool> deleteAllNotificationsApi() async {
    print("Deleting all notifications via API");

    try {
      final token = await AppLocalStorage.getUserToken();
      final userDataString = await AppLocalStorage.getUserData();

      if (userDataString.isEmpty) {
        print("User data not found for delete all notifications API");
        return false;
      }

      final userData = jsonDecode(userDataString);
      final userDetails = userData['userDataArray'];
      final userId = userDetails['user_id']?.toString() ?? '';

      if (userId.isEmpty) {
        print("User ID not found for delete all notifications API");
        return false;
      }

      final response = await http.post(
        Uri.parse(AppApiUrl.deleteAllNotification),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'user_id': userId}),
      );

      print("Delete All Notifications API Status Code: ${response.statusCode}");
      print("Delete All Notifications API Response: ${response.body}");

      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          print("Successfully deleted all notifications via API");
          // Clear local list
          clearAllNotifications();
          return true;
        } else {
          print("API returned success: false");
          print("API message: ${responseData['msg']}");
          return false;
        }
      } else {
        print(
          "Delete all notifications API failed with status: ${response.statusCode}",
        );
        print("Response body: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error deleting all notifications via API: $e");
      return false;
    }
  }

  // Refresh notifications
  Future<void> refreshNotifications() async {
    await _loadNotifications();
  }

  // Update unread count
  void _updateUnreadCount() {
    _unreadCount = _notifications.where((n) => !n['isRead']).length;
  }

  // Get notifications by type
  List<Map<String, dynamic>> getNotificationsByType(String type) {
    return _notifications.where((n) => n['type'] == type).toList();
  }

  // Get unread notifications
  List<Map<String, dynamic>> get unreadNotifications {
    return _notifications.where((n) => !n['isRead']).toList();
  }

  // Get read notifications
  List<Map<String, dynamic>> get readNotifications {
    return _notifications.where((n) => n['isRead']).toList();
  }

  // Format timestamp
  String formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}
