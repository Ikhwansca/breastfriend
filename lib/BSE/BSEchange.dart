import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BSEChangePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        color: const Color(0xFFF7C3CC), // Set background color to #f7c3cc
        child: Stack(
          children: [
            // Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Circular graphic replaced with image
                  Container(
                    width: screenWidth * 0.5, // Adjust size dynamically
                    height: screenWidth * 0.5, // Keep it square
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/icon/bseicon.png', // Replace with your asset path
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Title text with Google Fonts
                  Text(
                    "Hasil Pemeriksaan Perubahan",
                    style: GoogleFonts.sanchez(
                      color: Colors.black, // Adjust text color for visibility
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  // Back button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: Colors.black, width: 1),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      minimumSize: Size(screenWidth * 0.6, 50),
                    ),
                    onPressed: () {
                      Navigator.pop(context); // Navigate back
                    },
                    child: Text(
                      "KEMBALI",
                      style: GoogleFonts.sanchez(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
