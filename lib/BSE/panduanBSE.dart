import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// Import the other pages
import 'package:breastfriend/PanduanBSE/panduan_visual.dart';
import 'package:breastfriend/PanduanBSE/panduan_fizikal.dart';
import 'package:breastfriend/PanduanBSE/panduan_perubahan.dart';
import 'package:breastfriend/PanduanBSE/panduan_tandabahaya.dart';
// Import the new page for “Tanda-tanda bahaya”

class PanduanBSEPage extends StatelessWidget {
  const PanduanBSEPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    // Height allocation (example):
    final double topReservedHeight = screenHeight * 0.2;
    final double halfOfSplit = screenHeight * 0.145;

    return Scaffold(
      body: Container(
        width: screenWidth,
        height: screenHeight,
        color: const Color(0xFFF7C3CC), // Pink background
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    // Title & Subtitle area
                    SizedBox(
                      height: topReservedHeight,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Main Title
                          Text(
                            "Panduan Pemeriksaan Sendiri Payudara (BSE)",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.sanchez(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Subtitle
                          Text(
                            "Bagaimanakah BSE Dilakukan?",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.sanchez(
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 1. Visual
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const BSEVisualPage()),
                      );
                    },
                    child: Container(
                      width: screenWidth,
                      height: halfOfSplit,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      // Remove 'color' and instead use an image in the BoxDecoration
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: const DecorationImage(
                          image: AssetImage('assets/bsebanner/1.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                      // You can remove 'padding' if you don’t need extra space
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                  const SizedBox(height: 16),
                    // 2. Pemeriksaan Fizikal
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const BSEFizikalPage()),
                      );
                    },
                    child: Container(
                      width: screenWidth,
                      height: halfOfSplit,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        // If you need rounded corners, keep the borderRadius
                        borderRadius: BorderRadius.circular(8),
                        // Set the background image here
                        image: const DecorationImage(
                          image: AssetImage("assets/bsebanner/2.png"),
                          fit: BoxFit.cover, // Ensures the image fills the container
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                    // 3. Periksa Perubahan
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const BSEPerubahanPage()),
                      );
                    },
                    child: Container(
                      width: screenWidth,
                      height: halfOfSplit,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: const DecorationImage(
                          image: AssetImage('assets/bsebanner/3.png'),
                          fit: BoxFit.cover,
                        ),
                      ),

                    ),
                  ),

                    const SizedBox(height: 16),
                    // 4. Ketahui tanda-tanda bahaya
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BSETandaBahayaPage(),
                        ),
                      );
                    },
                    child: Container(
                      width: screenWidth,
                      height: halfOfSplit,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      // Remove color in favor of a background image
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: const DecorationImage(
                          image: AssetImage('assets/bsebanner/4.png'),
                          fit: BoxFit.cover, // ensures the image fills the container
                        ),
                      ),
                      padding: const EdgeInsets.all(16),
                    ),
                  ),

                  const SizedBox(height: 20),

                    // KEMBALI button
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(color: Colors.black, width: 1),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: Size(screenWidth * 0.8, 50),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        "KEMBALI",
                        style: GoogleFonts.sanchez(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),

              // Back button (top-left)
              Positioned(
                top: 8,
                left: 8,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withOpacity(0.1),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
