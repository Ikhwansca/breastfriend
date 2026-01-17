import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/aktiviti/matchmemorygames.dart';

class SelectDifficultyPage extends StatelessWidget {
  const SelectDifficultyPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final buttonColor = const Color(0xFFFFB6C1);

    return Scaffold(
      extendBodyBehindAppBar: true, // 🔹 Extend body behind AppBar
      appBar: AppBar(
        backgroundColor: Colors.transparent, // 🔹 Make AppBar transparent
        elevation: 0,
        centerTitle: true,
        leading: IconButton( // 🔹 Back Button with White Color
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
          onPressed: () => Navigator.pop(context), // 🔙 Navigate back
        ),
      ),
      body: Stack(
        children: [
          // 🔹 Background Image Covering Entire Screen
          Positioned.fill(
            child: Image.asset(
              'assets/aktivitibanner/3.png', // Replace with your actual image asset
              fit: BoxFit.cover, // Ensures it covers the full screen
            ),
          ),

          // 🔹 Semi-Transparent Overlay for Readability


          // 🔹 Main Content
          Align(
            alignment: Alignment(0.0, 0.84), // 🔹 Moves content to 50% of the screen height
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title for difficulty selection
                  Text(
                    'Selamat Datang ke Matching Memory!',
                    style: GoogleFonts.sanchez(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),

                  const SizedBox(height: 24),

                  // Description about how to select difficulty
                  Text(
                    'Sila pilih tahap kesukaran yang anda mahu:',
                    style: GoogleFonts.sanchez(
                      fontSize: 16,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Difficulty Buttons
                  _buildDifficultyButton(
                    context,
                    label: 'Tahap 1 : Mudah',
                    color: buttonColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MatchingMemoryGamePage(level: 1),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildDifficultyButton(
                    context,
                    label: 'Tahap 2 : Sederhana',
                    color: buttonColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MatchingMemoryGamePage(level: 2),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildDifficultyButton(
                    context,
                    label: 'Tahap 3 : Susah',
                    color: buttonColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MatchingMemoryGamePage(level: 3),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

        ],
      ),
    );
  }

  Widget _buildDifficultyButton(
      BuildContext context, {
        required String label,
        required Color color,
        required VoidCallback onTap,
      }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: onTap,
        child: Text(
          label,
          style: GoogleFonts.sanchez(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
