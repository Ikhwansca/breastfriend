import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:breastfriend/Registration/getstarted.dart';
import 'package:breastfriend/aktiviti/aktivitiselection.dart';
import 'package:breastfriend/Reminder/kalendar.dart';
import 'package:breastfriend/BSE/panduanBSE.dart';
import 'package:breastfriend/HomePage/aboutuspage.dart'; // Import About Us Page
import 'package:breastfriend/globals.dart' as globals; // Import global language setting
import 'package:breastfriend/Profilepicture/profilepicture.dart';
import 'package:breastfriend/HomePage/termandcondition.dart';
class AppDrawer extends StatelessWidget {
  const AppDrawer({Key? key}) : super(key: key);

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMalay = globals.appLanguage == 'Bahasa Melayu';

    return Drawer(
      child: Column(
        children: [
          // App Logo
          Container(
            height: MediaQuery.of(context).size.height * 0.2,
            width: MediaQuery.of(context).size.width * 0.5,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/Logo/Cherit_noback.png'),
                fit: BoxFit.contain,
              ),
            ),
          ),

          // Drawer Options
          ListTile(
            leading: const Icon(Icons.event),
            title: Text(
              isMalay ? 'Aktiviti' : 'Activity',
              style: GoogleFonts.sanchez(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AktivitiSelection(onNavItemSelected: (_) {})),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text(
              isMalay ? 'Kalendar' : 'Calendar',
              style: GoogleFonts.sanchez(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CalendarPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(
              isMalay ? 'Tentang Kami' : 'About Us',
              style: GoogleFonts.sanchez(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutUsPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.book),
            title: Text(
              isMalay ? 'Panduan BSE' : 'BSE Guide',
              style: GoogleFonts.sanchez(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PanduanBSEPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(
              isMalay ? 'Profil' : 'Profile',
              style: GoogleFonts.sanchez(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: Text(
              isMalay ? 'Terma & Syarat' : 'Terms & Conditions',
              style: GoogleFonts.sanchez(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TermsConditionsPage()),
              );
            },
          ),


          const Spacer(),

          // App Info Section
          Text(
            'Breastiku!',
            style: GoogleFonts.sanchez(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 10),
          Text(
            'Version 1.0.0',
            style: GoogleFonts.sanchez(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
          ),
          const SizedBox(height: 5),
          Text(
            isMalay ? 'Dibangunkan oleh\nUniversiti Kebangsaan Malaysia' : 'Developed by\nUniversiti Kebangsaan Malaysia',
            textAlign: TextAlign.center,
            style: GoogleFonts.sanchez(fontSize: 16, color: Colors.black54),
          ),

          // Logout Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
                label: Text(
                  isMalay ? 'Log Keluar' : 'Log Out',
                  style: GoogleFonts.sanchez(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
