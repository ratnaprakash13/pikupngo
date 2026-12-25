import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<dynamic> _notifications = [];
  List<dynamic> _filteredNotifications = [];
  bool _loading = false;
  String _activeFilter = 'all'; // 'all' | 'unread' | 'read'

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    if (!AuthService.isLoggedIn) return;
    setState(() {
      _loading = true;
    });

    final userId = AuthService.currentUser!['id'];
    final res = await NotificationService.getNotifications(userId);
    
    if (mounted) {
      setState(() {
        _notifications = res;
        _filterNotifications();
        _loading = false;
      });
    }
  }

  void _filterNotifications() {
    setState(() {
      if (_activeFilter == 'all') {
        _filteredNotifications = _notifications;
      } else if (_activeFilter == 'unread') {
        _filteredNotifications = _notifications.where((n) => !(n['isRead'] ?? false)).toList();
      } else if (_activeFilter == 'read') {
        _filteredNotifications = _notifications.where((n) => (n['isRead'] ?? false)).toList();
      }
    });
  }

  void _setFilter(String filter) {
    setState(() {
      _activeFilter = filter;
      _filterNotifications();
    });
  }

  int _getUnreadCount() {
    return _notifications.where((n) => !(n['isRead'] ?? false)).length;
  }

  Future<void> _markAsRead(dynamic n) async {
    if (n['isRead'] ?? false) return;
    final success = await NotificationService.markAsRead(n['id']);
    if (success && mounted) {
      setState(() {
        n['isRead'] = true;
        _filterNotifications();
      });
    }
  }

  Future<void> _markAllAsRead() async {
    if (!AuthService.isLoggedIn) return;
    final userId = AuthService.currentUser!['id'];
    final success = await NotificationService.markAllAsRead(userId);
    if (success && mounted) {
      setState(() {
        for (var n in _notifications) {
          n['isRead'] = true;
        }
        _filterNotifications();
      });
    }
  }

  void _onNotificationClick(dynamic n) {
    _markAsRead(n);
    final referenceId = n['referenceId'];
    if (referenceId != null) {
      Navigator.pushNamed(
        context,
        '/history',
        arguments: {'shipmentId': referenceId},
      );
    } else {
      Navigator.pushNamed(context, '/history');
    }
  }

  IconData _getNotificationIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'bid':
        return Icons.chat_bubble_outline;
      case 'counter':
        return Icons.swap_horiz;
      case 'accepted':
        return Icons.check_circle_outline;
      case 'rejected':
        return Icons.highlight_off;
      default:
        return Icons.notifications_none;
    }
  }

  Color _getNotificationColor(String? type) {
    switch (type?.toLowerCase()) {
      case 'bid':
        return const Color(0xFFFFC107);
      case 'counter':
        return AppColors.primary;
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return AppColors.secondaryText;
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final DateTime dt = DateTime.parse(dateStr).toLocal();
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final amPm = dt.hour >= 12 ? 'PM' : 'AM';
      final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final minute = dt.minute.toString().padLeft(2, '0');
      return '${months[dt.month - 1]} ${dt.day}, $hour:$minute $amPm';
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _getUnreadCount();

    return Scaffold(
      appBar: const Navbar(currentRoute: '/notifications'),
      endDrawer: const MobileDrawer(currentRoute: '/notifications'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: ResponsiveContainer(
                maxWidth: 650, // Matches Angular col-xl-6 container width
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.notifications, color: AppColors.primary, size: 28),
                            SizedBox(width: 8),
                            Text(
                              'Notifications',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkText,
                              ),
                            ),
                          ],
                        ),
                        if (_notifications.isNotEmpty)
                          TextButton.icon(
                            onPressed: _markAllAsRead,
                            icon: const Icon(Icons.done_all, size: 18),
                            label: const Text('Mark all as read', style: TextStyle(fontSize: 13)),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.secondaryText,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Filter Tabs
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _buildFilterTab('all', 'All'),
                          _buildFilterTab(
                            'unread',
                            'Unread',
                            badgeCount: unreadCount,
                          ),
                          _buildFilterTab('read', 'Read'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Content Section
                    if (_loading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 60),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_filteredNotifications.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            const Text(
                              'No Notifications',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.darkText),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'You do not have any notifications in this tab.',
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _filteredNotifications.length,
                        itemBuilder: (context, index) {
                          final n = _filteredNotifications[index];
                          final isRead = n['isRead'] ?? false;

                          return GestureDetector(
                            onTap: () => _onNotificationClick(n),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: isRead ? Colors.white : AppColors.primaryLight.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isRead ? Colors.grey.shade200 : AppColors.primary.withValues(alpha: 0.25),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Stack(
                                  children: [
                                    if (!isRead)
                                      Positioned(
                                        left: 0,
                                        top: 0,
                                        bottom: 0,
                                        child: Container(
                                          width: 4,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Icon container
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: isRead 
                                                  ? Colors.grey.shade100 
                                                  : AppColors.primary.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Icon(
                                              _getNotificationIcon(n['type']),
                                              color: isRead 
                                                  ? Colors.grey 
                                                  : _getNotificationColor(n['type']),
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 14),

                                          // Content text
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        n['title'] ?? '',
                                                        style: TextStyle(
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 14,
                                                          color: isRead 
                                                              ? AppColors.darkText.withOpacity(0.6) 
                                                              : AppColors.darkText,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      _formatDate(n['createdAt']),
                                                      style: TextStyle(
                                                        color: Colors.grey.shade500,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  n['message'] ?? '',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    height: 1.3,
                                                    color: isRead 
                                                        ? AppColors.secondaryText.withOpacity(0.6) 
                                                        : AppColors.secondaryText,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          // Optional mark as read individual check
                                          if (!isRead) ...[
                                            const SizedBox(width: 8),
                                            IconButton(
                                              onPressed: () => _markAsRead(n),
                                              icon: const Icon(Icons.check, size: 16, color: Colors.grey),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(),
                                              tooltip: 'Mark as read',
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
            const Footer(),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTab(String filter, String label, {int? badgeCount}) {
    final isActive = _activeFilter == filter;
    return Expanded(
      child: GestureDetector(
        onTap: () => _setFilter(filter),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                  color: isActive ? AppColors.darkText : AppColors.secondaryText,
                  fontSize: 13,
                ),
              ),
              if (badgeCount != null && badgeCount > 0) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
