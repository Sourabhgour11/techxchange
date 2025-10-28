import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/notification_provider.dart';
import '../../utilities/app_colors.dart';
import '../../utilities/app_fonts.dart';
import '../../utilities/app_languages.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  String _selectedFilter = 'all';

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
    return ChangeNotifierProvider(
      create: (context) => NotificationProvider(),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: _buildAppBar(),
        body: Consumer<NotificationProvider>(
          builder: (context, notificationProvider, child) {
            return AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      children: [
                        // _buildHeader(notificationProvider),
                        const SizedBox(height: 20),
                        _buildFilterTabs(),
                        const SizedBox(height: 20),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: () async {
                              await notificationProvider.refreshNotifications();
                            },
                            child: _buildNotificationsList(
                              notificationProvider,
                            ),
                          ),
                        ),
                      ],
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
      elevation: 0,
      centerTitle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      iconTheme: IconThemeData(color: AppColors.whiteColor),
      title: Text(
        AppLanguages.notification,
        style: TextStyle(
          fontFamily: AppFonts.fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.whiteColor,
        ),
      ),
      actions: [
        Consumer<NotificationProvider>(
          builder: (context, notificationProvider, child) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Delete All button
                if (notificationProvider.notifications.isNotEmpty)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_sweep_outlined,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () {
                      _showDeleteAllConfirmation(context, notificationProvider);
                    },
                  ),
              ],
            );
          },
        ),
      ],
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
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(4),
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
      child: Row(
        children: [
          _buildFilterTab('all', 'All'),
          _buildFilterTab('unread', 'Unread'),
          _buildFilterTab('read', 'Read'),
        ],
      ),
    );
  }

  Widget _buildFilterTab(String filter, String label) {
    final isSelected = _selectedFilter == filter;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = filter;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF616161),
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationsList(NotificationProvider notificationProvider) {
    if (notificationProvider.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading notifications...',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 16,
                color: const Color(0xFF616161),
              ),
            ),
          ],
        ),
      );
    }

    List<Map<String, dynamic>> filteredNotifications = [];

    switch (_selectedFilter) {
      case 'unread':
        filteredNotifications = notificationProvider.unreadNotifications;
        break;
      case 'read':
        filteredNotifications = notificationProvider.readNotifications;
        break;
      default:
        filteredNotifications = notificationProvider.notifications;
    }

    if (filteredNotifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _selectedFilter == 'all'
                  ? Icons.notifications_none_outlined
                  : _selectedFilter == 'unread'
                  ? Icons.mark_email_read_outlined
                  : Icons.done_all_outlined,
              size: 64,
              color: const Color(0xFF9E9E9E),
            ),
            const SizedBox(height: 16),
            Text(
              _selectedFilter == 'all'
                  ? 'No notifications yet'
                  : _selectedFilter == 'unread'
                  ? 'No unread notifications'
                  : 'No read notifications',
              style: TextStyle(
                fontFamily: AppFonts.fontFamily,
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF616161),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedFilter == 'all'
                  ? 'You\'ll see your notifications here'
                  : _selectedFilter == 'unread'
                  ? 'All caught up!'
                  : 'No notifications have been read yet',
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

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: filteredNotifications.length,
      itemBuilder: (context, index) {
        final notification = filteredNotifications[index];
        return _buildNotificationCard(notification, notificationProvider);
      },
    );
  }

  Widget _buildNotificationCard(
    Map<String, dynamic> notification,
    NotificationProvider notificationProvider,
  ) {
    final isUnread = !notification['isRead'];
    final notificationId = notification['id']?.toString() ?? '';

    print(
      "Building notification card - ID: $notificationId, Title: ${notification['title']}, isRead: ${notification['isRead']}",
    );

    return GestureDetector(
      onTap: () {
        if (isUnread) {
          print("Tapping notification to mark as read - ID: $notificationId");
          notificationProvider.markAsRead(notificationId);
        }
      },
      onHorizontalDragEnd: null, // Disable horizontal drag
      onVerticalDragEnd: null, // Disable vertical drag
      child: Container(
        key: ValueKey(notificationId),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: isUnread
              ? Border.all(
                  color: AppColors.primaryColor.withOpacity(0.3),
                  width: 1,
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          enableFeedback: false, // Disable haptic feedback
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: notification['color'].withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              notification['icon'],
              color: notification['color'],
              size: 24,
            ),
          ),
          title: Text(
            notification['title'],
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontSize: 16,
              fontWeight: isUnread ? FontWeight.w600 : FontWeight.w500,
              color: const Color(0xFF212121),
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              // Show username if available
              if (notification['username'] != null &&
                  notification['username'].toString().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'From: ${notification['username']}',
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              Text(
                notification['message'],
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  fontSize: 14,
                  color: const Color(0xFF616161),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    notificationProvider.formatTimestamp(
                      notification['timestamp'],
                    ),
                    style: TextStyle(
                      fontFamily: AppFonts.fontFamily,
                      fontSize: 12,
                      color: const Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ),
            ],
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (value) {
              print(
                "Popup menu action selected: $value for notification ID: $notificationId",
              );
              switch (value) {
                case 'mark_read':
                  notificationProvider.markAsRead(notificationId);
                  break;
                case 'delete':
                  _showDeleteConfirmation(
                    context,
                    notificationId,
                    notification['title'],
                    notificationProvider,
                  );
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'mark_read',
                child: Row(
                  children: [
                    Icon(
                      Icons.mark_email_read_outlined,
                      size: 20,
                      color: AppColors.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isUnread ? 'Mark as Read' : 'Mark as Unread',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 20, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(
                      'Delete',
                      style: TextStyle(
                        fontFamily: AppFonts.fontFamily,
                        fontSize: 14,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            child: Icon(Icons.more_vert, color: const Color(0xFF9E9E9E)),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    String notificationId,
    String title,
    NotificationProvider notificationProvider,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Delete Notification',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete this notification?\n\n"$title"',
            style: TextStyle(fontFamily: AppFonts.fontFamily),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  color: AppColors.textSecondaryColor,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                _showLoadingDialog();

                final success = await notificationProvider
                    .deleteNotificationApi(notificationId);

                // Check if widget is still mounted before accessing context
                if (!mounted) return;

                _hideLoadingDialog();

                if (success) {
                  _showSnackBar('Notification deleted successfully');
                } else {
                  _showSnackBar('Failed to delete notification', isError: true);
                }
              },
              child: Text(
                'Delete',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Helper method to safely show snackbar
  void _showSnackBar(String message, {bool isError = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : AppColors.primaryColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  // Helper method to safely show loading dialog
  void _showLoadingDialog() {
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
    }
  }

  // Helper method to safely hide loading dialog
  void _hideLoadingDialog() {
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _showDeleteAllConfirmation(
    BuildContext context,
    NotificationProvider notificationProvider,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Delete All Notifications',
            style: TextStyle(
              fontFamily: AppFonts.fontFamily,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete all notifications?\n\nThis action cannot be undone.',
            style: TextStyle(fontFamily: AppFonts.fontFamily),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  color: AppColors.textSecondaryColor,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close dialog
                _showLoadingDialog();

                // Call API to delete all notifications
                final success = await notificationProvider
                    .deleteAllNotificationsApi();

                // Check if widget is still mounted before accessing context
                if (!mounted) return;

                _hideLoadingDialog();

                if (success) {
                  _showSnackBar('All notifications deleted successfully');
                } else {
                  _showSnackBar(
                    'Failed to delete all notifications',
                    isError: true,
                  );
                }
              },
              child: Text(
                'Delete All',
                style: TextStyle(
                  fontFamily: AppFonts.fontFamily,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
