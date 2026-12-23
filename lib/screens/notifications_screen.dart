import 'package:flutter/material.dart';
import 'package:orvana/core/theme/app_colors.dart';
import 'package:orvana/providers/notification_provider.dart';
import 'package:orvana/widgets/states/empty_state.dart';
import 'package:provider/provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifProvider = context.watch<NotificationProvider>();
    final notifications = notifProvider.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          if (notifProvider.unreadCount > 0)
            TextButton(
              onPressed: notifProvider.markAllAsRead,
              child: const Text(
                'قراءة الكل',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? const EmptyState(
        icon: Icons.notifications_none,
        title: 'لا توجد إشعارات',
        subtitle: 'ستصلك هنا أحدث العروض وتحديثات طلباتك.',
      )
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final n = notifications[i];
          final isOrder = n.type == 'order';

          return Card(
            color: n.isRead ? null : AppColors.unreadBg,
            child: ListTile(
              onTap: () => notifProvider.markAsRead(n.id),
              leading: CircleAvatar(
                backgroundColor: (isOrder
                    ? AppColors.primaryBlue
                    : AppColors.warning)
                    .withOpacity(0.15),
                child: Icon(
                  isOrder
                      ? Icons.local_shipping_outlined
                      : Icons.local_offer_outlined,
                  color: isOrder
                      ? AppColors.primaryBlue
                      : AppColors.warning,
                ),
              ),
              title: Text(
                n.title,
                style: TextStyle(
                  fontWeight:
                  n.isRead ? FontWeight.w500 : FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(n.body, style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      n.dateText,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              trailing: !n.isRead
                  ? const Icon(
                Icons.circle,
                size: 10,
                color: AppColors.primaryBlue,
              )
                  : null,
            ),
          );
        },
      ),
    );
  }
}