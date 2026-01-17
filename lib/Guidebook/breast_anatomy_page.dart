import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/HomePage/bottomnavigationbar.dart';
import 'package:breastfriend/Guidebook/3Ddiagram.dart';
import 'package:breastfriend/HomePage/homepage.dart';
import 'package:breastfriend/Guidebook/bukupanduanpage.dart';
import 'package:breastfriend/Reminder/reminderpage.dart';
import 'package:breastfriend/BSE/bsepage.dart';
import 'package:breastfriend/aktiviti/aktivitiselection.dart';

class BreastAnatomyPage extends StatefulWidget {
  final Function(int) onItemSelected;

  const BreastAnatomyPage({
    super.key,
    required this.onItemSelected,
  });

  @override
  State<BreastAnatomyPage> createState() => _BreastAnatomyPageState();
}

class _BreastAnatomyPageState extends State<BreastAnatomyPage> {
  int _selectedIndex = 0; // For bottom navigation bar

  void _onNavItemSelected(int index) {
    if (index == 0) {
      // Navigate to Guidebook Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BukuPanduanPage(
            onItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else if (index == 1) {
      // Navigate to Reminder Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ReminderPage(
            onItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else if (index == 2) {
      // Navigate to HomePage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomePage(),
        ),
      );
    } else if (index == 3) {
      // Navigate to BSE Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MyBSEPage(
            onNavItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else if (index == 4) {
      // Navigate to Activity Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AktivitiSelection(
            onNavItemSelected: _onNavItemSelected,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Anatomi Payudara",
          style: GoogleFonts.sanchez(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF3F3), // Nude gradient start
              Color(0xFFFDEDE5), // Nude gradient end
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Content for Breast Anatomy Page\n(Add more content later)",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            // Button to navigate to 3D Breast Anatomy Page
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BreastAnatomy3DPage(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.purple.shade800,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Lihat dalam 3D",
                style: GoogleFonts.sanchez(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onItemSelected: _onNavItemSelected,
      ),
    );
  }
}
