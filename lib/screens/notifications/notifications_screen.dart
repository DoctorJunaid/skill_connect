import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/glass_container.dart';
import '../../theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<NotificationItem> _notifications = [
    NotificationItem(
      title: 'Booking Confirmed',
      message: 'Your booking with Ahmed Hassan has been confirmed for tomorrow at 9:00 AM',
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      type: NotificationType.booking,
      isRead: false,
    ),
    NotificationItem(
      title: 'Payment Successful',
      message: 'Payment of \$75 for electrical service has been processed successfully',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      type: NotificationType.payment,
      isRead: false,
    ),
    NotificationItem(
      title: 'New Message',
      message: 'Sarah Johnson sent you a message about your plumbing service',
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      type: NotificationType.message,
      isRead: true,
    ),
    NotificationItem(
      title: 'Service Completed',
      message: 'Mike Rodriguez has marked your car repair service as completed',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      type: NotificationType.service,
      isRead: true,
    ),
    NotificationItem(
      title: 'Review Reminder',
      message: 'Please rate your experience with Lisa Chen for the cleaning service',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      type: NotificationType.review,
      isRead: true,
    ),
    NotificationItem(
      title: 'Special Offer',
      message: 'Get 20% off on your next electrical service booking this week!',
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
      type: NotificationType.promotion,
      isRead: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _markAllAsRead,
            child: Text(
              'Mark all read',
              style: TextStyle(
                color: AppTheme.primaryAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: AnimatedGradientBackground(
        child: _notifications.isEmpty ? _buildEmptyState() : _buildNotificationsList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: AppTheme.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No Notifications',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'re all caught up!',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList() {
    final unreadNotifications = _notifications.where((n) => !n.isRead).toList();
    final readNotifications = _notifications.where((n) => n.isRead).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (unreadNotifications.isNotEmpty) ...[
            Text(
              'New',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            ...unreadNotifications.asMap().entries.map((entry) {
              final index = entry.key;
              final notification = entry.value;
              return _buildNotificationCard(notification, index);
            }),
            const SizedBox(height: 32),
          ],
          if (readNotifications.isNotEmpty) ...[
            Text(
              'Earlier',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            ...readNotifications.asMap().entries.map((entry) {
              final index = entry.key + unreadNotifications.length;
              final notification = entry.value;
              return _buildNotificationCard(notification, index);
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildNotificationCard(NotificationItem notification, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        onTap: () {
          setState(() {
            notification.isRead = true;
          });
        },
        color: notification.isRead 
            ? null 
            : AppTheme.primaryAccent.withOpacity(0.05),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getNotificationColor(notification.type).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getNotificationIcon(notification.type),
                color: _getNotificationColor(notification.type),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: notification.isRead 
                                ? AppTheme.textPrimary 
                                : AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: notification.isRead 
                          ? AppTheme.textSecondary 
                          : AppTheme.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatTimestamp(notification.timestamp),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(
      duration: 200.ms,
      delay: (index * 100).ms,
    ).slideX(begin: 0.3, end: 0);
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.booking:
        return Icons.calendar_today;
      case NotificationType.payment:
        return Icons.payment;
      case NotificationType.message:
        return Icons.message;
      case NotificationType.service:
        return Icons.check_circle;
      case NotificationType.review:
        return Icons.star;
      case NotificationType.promotion:
        return Icons.local_offer;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.booking:
        return AppTheme.primaryAccent;
      case NotificationType.payment:
        return AppTheme.electricalColor;
      case NotificationType.message:
        return AppTheme.plumbingColor;
      case NotificationType.service:
        return AppTheme.electricalColor;
      case NotificationType.review:
        return Colors.amber;
      case NotificationType.promotion:
        return AppTheme.mechanicColor;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }

  void _markAllAsRead() {
    setState(() {
      for (var notification in _notifications) {
        notification.isRead = true;
      }
    });
  }
}

enum NotificationType {
  booking,
  payment,
  message,
  service,
  review,
  promotion,
}

class NotificationItem {
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationType type;
  bool isRead;

  NotificationItem({
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
    required this.isRead,
  });
}