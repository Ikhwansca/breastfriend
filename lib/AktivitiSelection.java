// aktivitiselection.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AktivitiSelection extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const AktivitiSelection({
    Key? key,
    required this.selectedIndex,
    required this.onItemSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final backgroundColor = const Color(0xFF5D4A4F);
    final buttonColor = const Color(0xFFFFB6C1);
    final textColor = Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Aktiviti',
          style: GoogleFonts.sanchez(
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        backgroundColor: backgroundColor,
        elevation: 0,
      ),
      backgroundColor: backgroundColor,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Uji diri anda dengan bermain permainan dan kuiz!',
              style: GoogleFonts.sanchez(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                // Handle navigation or action
                // For example:
                // Navigator.push(context, MaterialPageRoute(builder: (_) => UjianFaktaPage()));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                'UJIAN FAKTA PAYUDARA',
                style: GoogleFonts.sanchez(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Handle navigation or action
                // For example:
                // Navigator.push(context, MaterialPageRoute(builder: (_) => MatchingMemoryPage()));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                '"MATCHING MEMORY"',
                style: GoogleFonts.sanchez(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onItemSelected,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.quiz),
            label: 'Aktiviti',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
