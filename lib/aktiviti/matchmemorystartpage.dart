import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/aktiviti/difficulty_selection.dart'; // Import the new page

class MatchingMemoryStartPage extends StatelessWidget {
  const MatchingMemoryStartPage({Key? key}) : super(key: key);

  Widget _buildBulletPoint(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '• ',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.sanchez(
              fontSize: 16,
              color: Colors.black87,
            ),
            textAlign: TextAlign.justify,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttonColor = const Color(0xFFFFB6C1);

    return Scaffold(
      extendBodyBehindAppBar: true, // 🔹 Extends body behind AppBar
      appBar: AppBar(
        backgroundColor: Colors.transparent, // 🔹 Make AppBar Transparent
        elevation: 0, // 🔹 Remove AppBar shadow
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
          onPressed: () {
            Navigator.pop(context); // 🔙 Navigate back
          },
        ),
      ),
      body: Stack(
        children: [

          // 🔹 Background color to replace white space
          Container(
            color: const Color(0xFFfebc59), // Set this to match your theme
            width: double.infinity,
            height: double.infinity,
          ),

          // 🔹 Add Back Button at the Top Left


          // Background Image Covering Entire Screen
          Positioned.fill(
            child: Image.asset(
              'assets/aktivitibanner/3.png', // Replace with your background image asset path
              fit: BoxFit.cover, // Covers the entire screen
            ),
          ),


          // Main Content
          SafeArea(
            child: Column(
              children: [
                // Spacer to push content down (80% from top)
                SizedBox(height: MediaQuery.of(context).size.height * 0.5),

                Center(
                  child: Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 2),

                        // Cara Permainan Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              // Show instructions dialog
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    backgroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.0),
                                    ),
                                    title: Text(
                                      'CARA PERMAINAN',
                                      style: GoogleFonts.sanchez(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    content: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(height: 8),
                                          _buildBulletPoint(
                                            'Pemain akan bergilir-gilir membalikkan dua kad pada setiap giliran.',
                                          ),
                                          const SizedBox(height: 8),
                                          _buildBulletPoint(
                                            'Kad pertama yang dibalikkan adalah kad soalan, dan kad kedua adalah kad jawapan.',
                                          ),
                                          const SizedBox(height: 8),
                                          _buildBulletPoint(
                                            'Jika pemain membalikkan soalan dan jawapan yang tepat, pemain akan mendapat satu mata dan kedua-dua kad akan dikeluarkan dari grid.',
                                          ),
                                          const SizedBox(height: 8),
                                          _buildBulletPoint(
                                            'Jika kad tidak sesuai, pemain perlu membalikkan semula kedua-dua kad dan mencuba lagi.',
                                          ),
                                          const SizedBox(height: 8),
                                          _buildBulletPoint(
                                            'Masa akan direkodkan untuk melihat berapa lama ia mengambil masa sehingga semua kad dikeluarkan.',
                                          ),
                                        ],
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: Text(
                                          'Tutup',
                                          style: GoogleFonts.sanchez(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: buttonColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Text(
                              'Cara Permainan',
                              style: GoogleFonts.sanchez(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Mula Button -> Go to SelectDifficultyPage
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SelectDifficultyPage(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: buttonColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Text(
                              'Mula',
                              style: GoogleFonts.sanchez(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

        ],
      ),
    );
  }
}
