
import 'package:flutter/material.dart';

//------------- DASHBOARD SIDEBAR ------------------

class AdminSidebar extends StatelessWidget {
  final String selectedMenu;
  final ValueChanged<String> onMenuTap;
  final VoidCallback onLogout;
  final String adminName;

  const AdminSidebar({
    super.key,
    required this.selectedMenu,
    required this.onMenuTap,
    required this.onLogout,
    required this.adminName,
  });

  static const Color gold = Color(0xFFC6A15B);
  static const Color cream = Color(0xFFF6F3EC);
  static const Color black = Color(0xFF171717);
  static const Color muted = Color(0xFF888888);
  static const Color border = Color(0xFFE9E2D6);

  Widget _menuItem(String title, IconData icon) {
    final selected = selectedMenu == title;

    return InkWell(
      onTap: () {
        if (title == 'Log Out') {
          onLogout();
        } else {
          onMenuTap(title);
        }
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFFBF2E3)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? gold : muted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: selected ? black : muted,
                  fontSize: 13,
                  fontWeight:
                  selected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
            if (selected)
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: gold,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      margin: const EdgeInsets.fromLTRB(12, 12, 0, 12),
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: black,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: gold,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'BASIKA',
                style: TextStyle(
                  color: black,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            adminName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'MAIN MENU',
            style: TextStyle(
              color: muted,
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          _menuItem('Overview', Icons.dashboard_outlined),
          _menuItem('Products', Icons.inventory_2_outlined),
          _menuItem('Orders', Icons.shopping_bag_outlined),
          _menuItem('Invoice', Icons.receipt_long_outlined),
          _menuItem('Roles', Icons.people_outline),
          _menuItem('Customer', Icons.person_outline),
          _menuItem('Help Desk', Icons.help_outline),
          _menuItem('Settings', Icons.settings_outlined),

          const Spacer(),
          const Divider(color: border),
          _menuItem('Log Out', Icons.logout_rounded),
        ],
      ),
    );
  }
}
