import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF121212)
          : const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Notifications',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text(
              'Mark all read',
              style: TextStyle(
                color: Color(0xFF00A86B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildNotificationCard(
            icon: Icons.assignment,
            iconColor: Color(0xFF00A86B),
            iconBgColor: Color(0xFFE0F7F0),
            title: 'New Order Assigned',
            message:
                'You have been assigned order #VEG-157 for collection from Farmer Murthy',
            time: '5 mins ago',
            isUnread: true,
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            icon: Icons.check_circle,
            iconColor: Color(0xFF00A86B),
            iconBgColor: Color(0xFFE0F7F0),
            title: 'Payment Received',
            message:
                'Payment of ₹2,450 for order #VEG-156 has been credited to your account',
            time: '1 hour ago',
            isUnread: true,
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            icon: Icons.local_shipping,
            iconColor: Color(0xFF4A90E2),
            iconBgColor: Color(0xFFE3F2FD),
            title: 'Delivery Reminder',
            message:
                'Order #AIR-201 needs to be delivered to Airport Terminal 1 by 4:00 PM',
            time: '2 hours ago',
            isUnread: true,
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            icon: Icons.info,
            iconColor: Color(0xFFFFB300),
            iconBgColor: Color(0xFFFFF4E0),
            title: 'Route Update',
            message:
                'Traffic alert on your route to Whitefield. Consider alternate route.',
            time: '3 hours ago',
            isUnread: false,
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            icon: Icons.star,
            iconColor: Color(0xFFFFB300),
            iconBgColor: Color(0xFFFFF4E0),
            title: 'Achievement Unlocked',
            message: 'Congratulations! You completed 50 deliveries this month',
            time: 'Yesterday',
            isUnread: false,
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            icon: Icons.account_balance_wallet,
            iconColor: Color(0xFF00A86B),
            iconBgColor: Color(0xFFE0F7F0),
            title: 'Weekly Earnings Summary',
            message: 'You earned ₹12,450 this week. Keep up the great work!',
            time: 'Yesterday',
            isUnread: false,
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            icon: Icons.update,
            iconColor: Color(0xFF4A90E2),
            iconBgColor: Color(0xFFE3F2FD),
            title: 'App Update Available',
            message:
                'New version 2.1.0 is available with bug fixes and improvements',
            time: '2 days ago',
            isUnread: false,
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            icon: Icons.schedule,
            iconColor: Color(0xFFFFB300),
            iconBgColor: Color(0xFFFFF4E0),
            title: 'Pending Payment',
            message:
                'Payment for order #VEG-158 is pending. Expected by Jan 20, 2024',
            time: '2 days ago',
            isUnread: false,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildNotificationCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String message,
    required String time,
    required bool isUnread,
  }) {
    return Builder(
      builder: (context) {
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDarkMode
                ? (isUnread ? const Color(0xFF1E1E1E) : const Color(0xFF151515))
                : (isUnread ? Colors.white : Colors.grey[50]),
            borderRadius: BorderRadius.circular(16),
            border: isUnread
                ? Border.all(
                    color: Color(0xFF00A86B).withOpacity(0.2),
                    width: 1,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: isDarkMode
                                  ? Colors.white
                                  : const Color(0xFF1A1A1A),
                            ),
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Color(0xFF00A86B),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDarkMode ? Colors.white70 : Colors.grey[600],
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDarkMode ? Colors.white60 : Colors.grey[500],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
