import 'package:flutter/material.dart';
import '../pages/settings_page.dart';
import '../pages/help_support_page.dart';
import '../pages/remarks_page.dart';
import '../pages/login_page.dart';
import '../services/auth_service.dart';

class ProfileDrawer extends StatelessWidget {
  final String userName;
  final String driverId;
  final bool isActive;
  final Function(int)? onNavigate;

  const ProfileDrawer({
    super.key,
    required this.userName,
    required this.driverId,
    this.isActive = true,
    this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
            decoration: BoxDecoration(
              color: isDarkMode
                  ? const Color(0xFF2A2A2A)
                  : const Color(0xFF00A86B),
            ),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      userName.split(' ').map((e) => e[0]).join(),
                      style: TextStyle(
                        color: Color(0xFF00A86B),
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'ID: $driverId',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isActive ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isActive ? 'Active' : 'Inactive',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildMenuItem(context, Icons.dashboard, 'Dashboard', () {
                  Navigator.pop(context);
                  if (onNavigate != null) onNavigate!(0);
                }),
                _buildMenuItem(context, Icons.receipt_long, 'My Orders', () {
                  Navigator.pop(context);
                  if (onNavigate != null) onNavigate!(1);
                }),
                _buildMenuItem(
                  context,
                  Icons.local_gas_station,
                  'Expenses',
                  () {
                    Navigator.pop(context);
                    if (onNavigate != null) onNavigate!(2);
                  },
                ),
                _buildMenuItem(
                  context,
                  Icons.route,
                  'Excess KM',
                  () {
                    Navigator.pop(context);
                    if (onNavigate != null) onNavigate!(3);
                  },
                ),
                _buildMenuItem(
                  context,
                  Icons.payments,
                  'Advance Pay',
                  () {
                    Navigator.pop(context);
                    if (onNavigate != null) onNavigate!(4);
                  },
                ),
                _buildMenuItem(
                  context,
                  Icons.person,
                  'Profile',
                  () {
                    Navigator.pop(context);
                    if (onNavigate != null) onNavigate!(5);
                  },
                ),
                Divider(height: 24, color: isDarkMode ? Colors.white24 : null),
                _buildMenuItem(
                  context,
                  Icons.comment,
                  'Remarks',
                  () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RemarksPage(),
                      ),
                    );
                  },
                ),
                _buildMenuItem(context, Icons.settings, 'Settings', () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsPage(),
                    ),
                  );
                }),
                _buildMenuItem(
                  context,
                  Icons.help_outline,
                  'Help & Support',
                  () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HelpSupportPage(),
                      ),
                    );
                  },
                ),

              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () async {
                await AuthService().logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFF4757),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.logout, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Logout',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      leading: Icon(
        icon,
        color: isDarkMode ? Colors.white70 : const Color(0xFF00A86B),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
        ),
      ),
      onTap: onTap,
    );
  }
}
