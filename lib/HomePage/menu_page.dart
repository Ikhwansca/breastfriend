import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:breastfriend/Registration/getstarted.dart';
import 'package:breastfriend/aktiviti/aktivitiselection.dart';
import 'package:breastfriend/Reminder/kalendar.dart';
import 'package:breastfriend/BSE/panduanBSE.dart';
import 'package:breastfriend/HomePage/aboutuspage.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:breastfriend/Profilepicture/profilepicture.dart';
import 'package:breastfriend/HomePage/termandcondition.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({Key? key}) : super(key: key);

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMalay = globals.appLanguage == 'Bahasa Melayu';

    return Scaffold(
      backgroundColor: const Color(0xFFFFF3F3),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Close button (X) at top right
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, size: 40, color: Colors.black87),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),

                const SizedBox(height: 20),

                // App Logo at top left
                Container(
                  height: 80,
                  width: 120,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/Logo/Cherit_noback.png'),
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                    ),
                  ),
                ),

                const SizedBox(height: 60),

                // Menu items centered
                _buildMenuItem(
                  context,
                  label: isMalay ? 'Laman Utama' : 'Home',
                  isActive: false,
                  onTap: () => Navigator.pop(context),
                ),
                _buildMenuItem(
                  context,
                  label: isMalay ? 'Aktiviti' : 'Activity',
                  isActive: false,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AktivitiSelection(onNavItemSelected: (_) {}),
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  label: isMalay ? 'Kalendar' : 'Calendar',
                  isActive: false,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CalendarPage()),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  label: isMalay ? 'Panduan BSE' : 'BSE Guide',
                  isActive: false,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PanduanBSEPage()),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  label: isMalay ? 'Profil' : 'Profile',
                  isActive: false,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ProfilePage()),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  label: isMalay ? 'Tentang Kami' : 'About Us',
                  isActive: false,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AboutUsPage()),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  label: isMalay ? 'Terma & Syarat' : 'Terms & Conditions',
                  isActive: false,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const TermsConditionsPage()),
                    );
                  },
                ),

                const SizedBox(height: 60),

                // "LET'S TALK" button
                Center(
                  child: Container(
                    width: 250,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C2C2C),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(30),
                        onTap: () => _logout(context),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isMalay ? 'LOG KELUAR' : 'LOG OUT',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Icon(
                                Icons.logout,
                                color: Colors.white,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 80),

                // Social media icons at bottom
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildSocialIcon(Icons.facebook),
                    const SizedBox(width: 15),
                    _buildSocialIcon(Icons.video_library),
                    const SizedBox(width: 15),
                    _buildSocialIcon(Icons.music_note),
                    const SizedBox(width: 15),
                    _buildSocialIcon(Icons.link),
                  ],
                ),

                const SizedBox(height: 20),

                // App Info
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Breastiku!',
                        style: GoogleFonts.sanchez(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Version 1.0.0',
                        style: GoogleFonts.sanchez(
                          fontSize: 14,
                          color: Colors.black45,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        isMalay
                            ? 'Dibangunkan oleh\nUniversiti Kebangsaan Malaysia'
                            : 'Developed by\nUniversiti Kebangsaan Malaysia',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.sanchez(
                          fontSize: 12,
                          color: Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, {required String label, required bool isActive, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            if (isActive)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                ),
              ),
            if (isActive) const SizedBox(width: 15),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: isActive ? 28 : 24,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w400,
                color: isActive ? Colors.black87 : Colors.black54,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon) {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black38, width: 1),
      ),
      child: Icon(icon, color: Colors.black54, size: 22),
    );
  }
}
