import 'package:flutter/material.dart';
import 'package:learnova/Models/notification/notification_model.dart';
import 'package:learnova/state_mangment/notifications_provider.dart';
import 'package:provider/provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;

    return ChangeNotifierProvider(
      create: (_) => NotificationsProvider()..fetchNotifications(),
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: textColor),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Notifications',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),
          actions: [
            Consumer<NotificationsProvider>(
              builder: (context, provider, child) {
                if (provider.unreadCount > 0) {
                  return TextButton(
                    onPressed: () => provider.markAllAsRead(),
                    child: Text(
                      'Mark all as read',
                      style: TextStyle(color: primaryColor, fontSize: 13),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        body: Consumer<NotificationsProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (provider.error != null) {
              return Center(child: Text('Error: ${provider.error}'));
            }
            if (provider.notifications.isEmpty) {
              return Center(
                child: Text(
                  'No notifications',
                  style: TextStyle(color: secondaryTextColor),
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.notifications.length,
              itemBuilder: (context, index) {
                final notification = provider.notifications[index];
                return _buildNotificationTile(
                  notification,
                  primaryColor,
                  cardColor,
                  textColor,
                  secondaryTextColor,
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildNotificationTile(
    NotificationModel notification,
    Color primaryColor,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    final isUnread = notification.readAt == null;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isUnread ? primaryColor.withOpacity(0.05) : cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: primaryColor.withOpacity(0.1),
          child: Icon(Icons.notifications, color: primaryColor),
        ),
        title: Text(
          notification.title ?? '',
          style: TextStyle(
            fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
            color: textColor,
          ),
        ),
        subtitle: Text(
          notification.body ?? '',
          style: TextStyle(color: secondaryTextColor),
        ),
        trailing: isUnread
            ? Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                ),
              )
            : null,
      ),
    );
  }
}
