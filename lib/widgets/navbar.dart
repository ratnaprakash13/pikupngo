import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class Navbar extends StatefulWidget implements PreferredSizeWidget {
  final String currentRoute;
  final bool? isLoggedIn;
  final String? userName;

  const Navbar({
    super.key,
    this.currentRoute = '/',
    this.isLoggedIn,
    this.userName,
  });

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  State<Navbar> createState() => _NavbarState();
}

class _NavbarState extends State<Navbar> {
  int _unreadCount = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _checkNotifications();
    _startPoller();
  }

  @override
  void dispose() {
    _stopPoller();
    super.dispose();
  }

  void _startPoller() {
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _checkNotifications());
  }

  void _stopPoller() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _checkNotifications() async {
    final resolvedIsLoggedIn = widget.isLoggedIn ?? AuthService.isLoggedIn;
    if (!resolvedIsLoggedIn) {
      if (mounted && _unreadCount != 0) {
        setState(() {
          _unreadCount = 0;
        });
      }
      return;
    }
    final user = AuthService.currentUser;
    if (user == null || user['id'] == null) return;
    
    final notifications = await NotificationService.getNotifications(user['id']);
    final unread = notifications.where((n) => !(n['isRead'] ?? false)).length;
    if (mounted) {
      setState(() {
        _unreadCount = unread;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final resolvedIsLoggedIn = widget.isLoggedIn ?? AuthService.isLoggedIn;
    String resolvedUserName = widget.userName ?? (AuthService.currentUser != null 
        ? '${AuthService.currentUser!['firstName'] ?? ''} ${AuthService.currentUser!['lastName'] ?? ''}'.trim()
        : 'User');
    if (resolvedUserName.isEmpty) resolvedUserName = 'User';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.secondaryText.withOpacity(0.15)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        child: ResponsiveContainer(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
            // Brand Logo
            InkWell(
              onTap: () => Navigator.pushReplacementNamed(context, '/'),
              child: Image.asset(
                'assets/images/logo.png',
                height: 38,
                errorBuilder: (context, error, stackTrace) {
                  return const Text(
                    'Pikup N Go',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  );
                },
              ),
            ),
            const Spacer(),

            if (isDesktop) ...[
              // Navigation Links
              _NavLink(title: 'Home', route: '/', currentRoute: widget.currentRoute),
              _NavLink(title: 'About Pickup', route: '/about', currentRoute: widget.currentRoute),
              _NavLink(title: 'Request Pickup', route: '/newshipment', currentRoute: widget.currentRoute),
              _NavLink(title: 'Track Delivery', route: '/history', currentRoute: widget.currentRoute),
              _NavLink(title: 'For Drivers', route: '/drive', currentRoute: widget.currentRoute),
              _NavLink(title: 'Contact', route: '/contact', currentRoute: widget.currentRoute),

              const SizedBox(width: 16),
              const VerticalDivider(width: 1, indent: 15, endIndent: 15),
              const SizedBox(width: 16),

              // Auth Actions
              if (!resolvedIsLoggedIn) ...[
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  child: const Text('Login', style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/register'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  child: const Text('Register'),
                ),
              ] else ...[
                // Bell Icon with Badge for Desktop
                IconButton(
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.notifications_none, color: AppColors.darkText),
                      if (_unreadCount > 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 14,
                              minHeight: 14,
                            ),
                            child: Text(
                              '$_unreadCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                  onPressed: () => Navigator.pushNamed(context, '/notifications'),
                ),
                const SizedBox(width: 16),

                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'profile') Navigator.pushNamed(context, '/profile');
                    if (value == 'drive') Navigator.pushNamed(context, '/driver-profile');
                    if (value == 'history') Navigator.pushNamed(context, '/history');
                    if (value == 'logout') {
                      AuthService.logout();
                      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'profile',
                      child: Row(
                        children: const [
                          Icon(Icons.person, color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text('Profile'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'drive',
                      child: Row(
                        children: const [
                          Icon(Icons.local_shipping, color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text('Driver Portal'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'history',
                      child: Row(
                        children: const [
                          Icon(Icons.history, color: AppColors.secondaryText, size: 20),
                          SizedBox(width: 8),
                          Text('My Shipments'),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'logout',
                      child: Row(
                        children: const [
                          Icon(Icons.logout, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text('Logout', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primaryLight,
                        child: Icon(Icons.person, color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 8),
                      Text('Welcome, $resolvedUserName', style: const TextStyle(fontWeight: FontWeight.w600)),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ],
            ] else ...[
              // Bell Icon with Badge for Mobile
              if (resolvedIsLoggedIn) ...[
                IconButton(
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.notifications_none, color: AppColors.darkText),
                      if (_unreadCount > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 14,
                              minHeight: 14,
                            ),
                            child: Text(
                              '$_unreadCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                  onPressed: () => Navigator.pushNamed(context, '/notifications'),
                ),
                const SizedBox(width: 8),
              ],

              // Mobile Drawer Menu Icon
              IconButton(
                icon: const Icon(Icons.menu, color: AppColors.darkText, size: 28),
                onPressed: () => Scaffold.of(context).openEndDrawer(),
              ),
            ],
          ],
        ),
      ),
    ),
  );
  }
}

class _NavLink extends StatelessWidget {
  final String title;
  final String route;
  final String currentRoute;

  const _NavLink({
    required this.title,
    required this.route,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = currentRoute == route;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: InkWell(
        onTap: () {
          if (!isActive) {
            Navigator.pushReplacementNamed(context, route);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: isActive ? AppColors.primary : AppColors.darkText,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}

class MobileDrawer extends StatefulWidget {
  final String currentRoute;
  final bool? isLoggedIn;

  const MobileDrawer({
    super.key,
    required this.currentRoute,
    this.isLoggedIn,
  });

  @override
  State<MobileDrawer> createState() => _MobileDrawerState();
}

class _MobileDrawerState extends State<MobileDrawer> {
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _checkNotifications();
  }

  Future<void> _checkNotifications() async {
    final resolvedIsLoggedIn = widget.isLoggedIn ?? AuthService.isLoggedIn;
    if (!resolvedIsLoggedIn) return;
    final user = AuthService.currentUser;
    if (user == null || user['id'] == null) return;
    
    final notifications = await NotificationService.getNotifications(user['id']);
    final unread = notifications.where((n) => !(n['isRead'] ?? false)).length;
    if (mounted) {
      setState(() {
        _unreadCount = unread;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedIsLoggedIn = widget.isLoggedIn ?? AuthService.isLoggedIn;
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(color: AppColors.darkNavy),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 32,
                    errorBuilder: (context, error, stackTrace) => const Text(
                      'Pikup N Go',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: AppColors.primary),
              title: const Text('Home'),
              onTap: () => Navigator.pushReplacementNamed(context, '/'),
            ),
            ListTile(
              leading: const Icon(Icons.info, color: AppColors.primary),
              title: const Text('About Pickup'),
              onTap: () => Navigator.pushReplacementNamed(context, '/about'),
            ),
            ListTile(
              leading: const Icon(Icons.local_shipping, color: AppColors.primary),
              title: const Text('Request Pickup'),
              onTap: () => Navigator.pushReplacementNamed(context, '/newshipment'),
            ),
            ListTile(
              leading: const Icon(Icons.history, color: AppColors.primary),
              title: const Text('Track Delivery'),
              onTap: () => Navigator.pushReplacementNamed(context, '/history'),
            ),
            ListTile(
              leading: const Icon(Icons.directions_car, color: AppColors.primary),
              title: const Text('For Drivers'),
              onTap: () => Navigator.pushReplacementNamed(context, '/drive'),
            ),
            ListTile(
              leading: const Icon(Icons.contact_support, color: AppColors.primary),
              title: const Text('Contact'),
              onTap: () => Navigator.pushReplacementNamed(context, '/contact'),
            ),
            const Divider(),
            if (!resolvedIsLoggedIn) ...[
              ListTile(
                leading: const Icon(Icons.login, color: AppColors.authPurple),
                title: const Text('Login'),
                onTap: () => Navigator.pushNamed(context, '/login'),
              ),
              ListTile(
                leading: const Icon(Icons.person_add, color: AppColors.authPurple),
                title: const Text('Register'),
                onTap: () => Navigator.pushNamed(context, '/register'),
              ),
            ] else ...[
              ListTile(
                leading: const Icon(Icons.person, color: AppColors.primary),
                title: const Text('My Profile'),
                onTap: () => Navigator.pushNamed(context, '/profile'),
              ),
              ListTile(
                leading: const Icon(Icons.local_shipping, color: AppColors.primary),
                title: const Text('Driver Portal'),
                onTap: () => Navigator.pushNamed(context, '/drive'),
              ),
              ListTile(
                leading: const Icon(Icons.notifications, color: AppColors.primary),
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Notifications'),
                    if (_unreadCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$_unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                onTap: () => Navigator.pushNamed(context, '/notifications'),
              ),
              ListTile(
                leading: const Icon(Icons.history, color: AppColors.primary),
                title: const Text('My Shipments'),
                onTap: () => Navigator.pushNamed(context, '/history'),
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Logout', style: TextStyle(color: Colors.red)),
                onTap: () {
                  AuthService.logout();
                  Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
