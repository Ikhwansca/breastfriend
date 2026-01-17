import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/globals.dart' as globals; // Import global language setting

class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isMalay = globals.appLanguage == 'Bahasa Melayu';

    // Translated Texts
    final String pageTitle = isMalay ? "Terma & Syarat" : "Terms & Conditions";
    final String introduction = isMalay
        ? "Selamat datang ke aplikasi Breastiku! Dengan menggunakan aplikasi ini, anda bersetuju untuk mematuhi syarat dan peraturan berikut."
        : "Welcome to the Breastiku application! By using this app, you agree to comply with the following terms and conditions.";

    final String usagePolicy = isMalay
        ? "**1. Polisi Penggunaan**\nAplikasi ini bertujuan untuk memberikan kesedaran dan pendidikan tentang pemeriksaan sendiri payudara (BSE). Ia tidak menggantikan nasihat atau diagnosis perubatan profesional."
        : "**1. Usage Policy**\nThis application is intended to provide awareness and education about breast self-examination (BSE). It does not replace professional medical advice or diagnosis.";

    final String dataPrivacy = isMalay
        ? "**2. Privasi & Keselamatan Data**\nKami menghormati privasi anda. Sebarang data yang dikumpulkan adalah untuk tujuan meningkatkan pengalaman pengguna. Data peribadi tidak akan dikongsi tanpa kebenaran anda."
        : "**2. Data Privacy & Security**\nWe respect your privacy. Any data collected is solely to improve user experience. Your personal data will not be shared without your consent.";

    final String userResponsibilities = isMalay
        ? "**3. Tanggungjawab Pengguna**\nPengguna bertanggungjawab untuk menggunakan aplikasi dengan cara yang beretika. Sebarang penyalahgunaan aplikasi boleh menyebabkan akses anda disekat."
        : "**3. User Responsibilities**\nUsers are responsible for using the application ethically. Any misuse of the app may result in restricted access.";

    final String limitationLiability = isMalay
        ? "**4. Had Liabiliti**\nUniversiti Kebangsaan Malaysia tidak bertanggungjawab ke atas sebarang kecederaan, kerugian, atau kesan negatif yang timbul akibat penggunaan aplikasi ini."
        : "**4. Limitation of Liability**\nUniversiti Kebangsaan Malaysia is not responsible for any injuries, losses, or negative effects arising from the use of this application.";

    final String contactInfo = isMalay
        ? "**5. Maklumat Hubungan**\nJika anda mempunyai sebarang pertanyaan, sila hubungi kami di breastiku@ukm.edu.my"
        : "**5. Contact Information**\nIf you have any inquiries, please contact us at breastiku@ukm.edu.my";

    final String backButtonLabel = isMalay ? "Kembali" : "Back";

    return Scaffold(
      appBar: AppBar(
        title: Text(pageTitle, style: GoogleFonts.sanchez(fontWeight: FontWeight.bold)),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Introduction
            Text(
              introduction,
              textAlign: TextAlign.justify,
              style: GoogleFonts.sanchez(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 15),

            // Terms Sections
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSection(usagePolicy),
                    _buildSection(dataPrivacy),
                    _buildSection(userResponsibilities),
                    _buildSection(limitationLiability),
                    _buildSection(contactInfo),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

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

  /// Helper Function to Build Section Text
  Widget _buildSection(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        text,
        textAlign: TextAlign.justify,
        style: GoogleFonts.sanchez(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
  }
}
