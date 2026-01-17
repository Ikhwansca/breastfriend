import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/globals.dart' as Globals;

class BottomNavBar extends StatelessWidget {
  final int selectedIndex; // To track the selected tab
  final Function(int) onItemSelected; // Callback for tab selection

  const BottomNavBar({
    Key? key,
    this.selectedIndex = 2, // Default index is Home
    required this.onItemSelected,
  }) : super(key: key);

  String _getLocalizedLabel(String english, String malay) {
    return Globals.appLanguage == 'English' ? english : malay;
  }

  // Helper to build navigation item
  Widget _buildNavItem(IconData icon, IconData selectedIcon, String label, int index) {
    final bool isSelected = selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => onItemSelected(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? selectedIcon : icon,
              size: 26,
              color: isSelected ? Colors.pinkAccent : Colors.white,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.sanchez(
                fontSize: 10,
                color: isSelected ? Colors.pinkAccent : Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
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
      decoration: const BoxDecoration(
        color: Color(0xFF5D4A4F),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Guidebook
              _buildNavItem(
                Icons.menu_book_outlined,
                Icons.menu_book,
                _getLocalizedLabel("Guide", "Panduan"),
                0,
              ),
              // Reminders
              _buildNavItem(
                Icons.notifications_outlined,
                Icons.notifications,
                _getLocalizedLabel("Reminder", "Peringatan"),
                1,
              ),
              // Home
              _buildNavItem(
                Icons.home_outlined,
                Icons.home,
                _getLocalizedLabel("Home", "Utama"),
                2,
              ),
              // My BSE
              _buildNavItem(
                Icons.favorite_outline,
                Icons.favorite,
                _getLocalizedLabel("My BSE", "BSE Saya"),
                3,
              ),
              // Activity
              _buildNavItem(
                Icons.sports_esports_outlined,
                Icons.sports_esports,
                _getLocalizedLabel("Activity", "Aktiviti"),
                4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
