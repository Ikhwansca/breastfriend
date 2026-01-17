import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'quiz_page.dart'; // Import your QuizPage for "Main Sendiri"

class UjianFaktaSelectionPage extends StatelessWidget {
  const UjianFaktaSelectionPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final buttonColor = const Color(0xFFFFB6C1);
    final textColor = Colors.white;

    return Scaffold(
      extendBodyBehindAppBar: true, // 🔹 Extend background behind AppBar
      appBar: AppBar(
        backgroundColor: Colors.transparent, // 🔹 Transparent AppBar
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black), // 🔹 White back button
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // 🔹 Full-screen background image
          Positioned.fill(
            child: Image.asset(
              'assets/aktivitibanner/4.png', // Replace with your actual image asset
              fit: BoxFit.cover, // Ensures it covers the entire screen
            ),
          ),

          // 🔹 Content Box
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3), // 🔹 Adjusted transparency
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title
                    Text(
                      'UJIAN FAKTA PAYUDARA!',
                      style: GoogleFonts.sanchez(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),

                    // Subtitle/Description
                    Text(
                      'Uji diri anda dengan menjawab kuiz ini, sejauh mana anda mengenali payudara anda.',
                      style: GoogleFonts.sanchez(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),

                    // Buttons
                    _buildQuizButton(context, 'MULA', buttonColor, () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => QuizPage(startingIndex: 0)),
                      );
                    }),
                    const SizedBox(height: 16),

                    _buildQuizButton(context, 'LIHAT SKOR', buttonColor, () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Lihat Skor coming soon!')),
                      );
                    }),
                    const SizedBox(height: 16),

                    _buildQuizButton(context, 'MAIN DENGAN RAKAN', buttonColor, () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Main dengan Rakan coming soon!')),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizButton(BuildContext context, String label, Color color, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 2,
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: Text(
        label,
        style: GoogleFonts.sanchez(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }
}
