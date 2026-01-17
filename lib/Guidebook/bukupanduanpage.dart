import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/HomePage/bottomnavigationbar.dart';
import 'package:breastfriend/Guidebook/breastAnatomypages.dart';
import 'package:breastfriend/Guidebook/syptompage.dart';
import 'package:breastfriend/Guidebook/riskpage.dart';
import 'package:breastfriend/Guidebook/saringanpage.dart';
import 'package:breastfriend/HomePage/homepage.dart';
import 'package:breastfriend/Reminder/reminderpage.dart';
import 'package:breastfriend/BSE/bsepage.dart';
import 'package:breastfriend/aktiviti/aktivitiselection.dart';
import 'package:breastfriend/globals.dart' as globals;

class BukuPanduanPage extends StatefulWidget {
  final Function(int) onItemSelected;

  const BukuPanduanPage({
    Key? key,
    required this.onItemSelected,
  }) : super(key: key);

  @override
  State<BukuPanduanPage> createState() => _BukuPanduanPageState();
}

class _BukuPanduanPageState extends State<BukuPanduanPage> {
  int _selectedIndex = 0; // Guidebook page is index 0

  void _onNavItemSelected(int index) {
    if (index == 0) {
      // Already on Guidebook page, just update state
      setState(() {
        _selectedIndex = index;
      });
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
      // Navigate to MyBSEPage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MyBSEPage(
            onNavItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else if (index == 4) {
      // Navigate to AktivitiSelection Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AktivitiSelection(
            onNavItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double sectionHeight = MediaQuery.of(context).size.height * 0.2;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          globals.appLanguage == 'Bahasa Melayu' ? 'Buku Panduan' : 'Guidebook',
          style: GoogleFonts.sanchez(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Section 1:
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const BreastAnatomyPage()),
                  );
                },

                child: ClipRRect(
                  // You can keep this if you want the image clipped to the rounded shape.
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: sectionHeight,
                    decoration: BoxDecoration(
                      // Adding a border
                      border: Border.all(
                        color: Colors.black, // Your preferred border color
                        width: 3,          // Border thickness
                      ),
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: AssetImage('assets/panduanpic/Breast.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Section 2: Pentingkah?
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SymptomPage()),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: sectionHeight,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.black,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: AssetImage('assets/panduanpic/gejala.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Section 3: Bilakah?
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => RiskPage()),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: sectionHeight,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.black,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: AssetImage('assets/panduanpic/risiko.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Section 4: Adakah Ini Kali Pertama Anda?
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SaringaPage()),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: sectionHeight,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.black,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: AssetImage('assets/panduanpic/Screen.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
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
