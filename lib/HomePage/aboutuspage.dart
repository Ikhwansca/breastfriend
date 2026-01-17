import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/globals.dart' as globals; // Import global language setting

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Detect the current app language from globals
    final bool isMalay = globals.appLanguage == 'Bahasa Melayu';

    // Translated Text
    final String pageTitle = isMalay ? "Tentang Kami" : "About Us";
    final String universityText = isMalay
        ? "Aplikasi ini dibangunkan oleh Universiti Kebangsaan Malaysia sebagai satu inisiatif untuk meningkatkan kesedaran tentang pemeriksaan sendiri payudara."
        : "This app is developed by Universiti Kebangsaan Malaysia as an initiative to raise awareness about breast self-examination.";
    final String versionLabel = isMalay ? "Versi Aplikasi" : "App Version";
    final String developedByLabel = isMalay ? "Dibangunkan oleh" : "Developed by";
    final String backButtonLabel = isMalay ? "Kembali" : "Back";

    return Scaffold(
      appBar: AppBar(
        title: Text(
          pageTitle,
          style: GoogleFonts.sanchez(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFFFF3F3),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // App Logo
            Center(
              child: Image.asset(
                'assets/Logo/Cherit_noback.png',
                width: 150,
                height: 150,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),

            // About Text
            Text(
              universityText,
              textAlign: TextAlign.center,
              style: GoogleFonts.sanchez(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 20),

            // App Version & Developer Info
            Text(
              "$versionLabel: 1.0.0",
              style: GoogleFonts.sanchez(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 10),
            Text(
              "$developedByLabel: Universiti Kebangsaan Malaysia",
              textAlign: TextAlign.center,
              style: GoogleFonts.sanchez(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
            ),

            const Spacer(),

            // Back Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  backButtonLabel,
                  style: GoogleFonts.sanchez(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
