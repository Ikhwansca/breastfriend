import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class ReminderFirstPage extends StatelessWidget {
  final VoidCallback onYesSelected;
  final VoidCallback onFirstDaySelected;
  final VoidCallback onNoSelected;
  final VoidCallback onContinueSelected; // Callback for "Teruskan"

  const ReminderFirstPage({
    Key? key,
    required this.onYesSelected,
    required this.onFirstDaySelected,
    required this.onNoSelected,
    required this.onContinueSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get today’s date
    final int todayDay = DateTime.now().day;
    final String fullDate = DateFormat('dd MMMM yyyy', 'ms').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFF3E3E3E), // Dark background
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Text(
                "Kemaskini Waktu Haid",
                style: GoogleFonts.sanchez(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              // Circle showing today's day
              Container(
                width: 160,
                height: 160,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white, // White circle
                ),
                child: Center(
                  child: Text(
                    '$todayDay', // E.g., "4"
                    style: GoogleFonts.sanchez(
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Full date below the circle
              Text(
                fullDate, // E.g., "21 January 2025"
                style: GoogleFonts.sanchez(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Question text
              Text(
                "Adakah anda sedang haid?",
                style: GoogleFonts.sanchez(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              _buildOutlinedButton("Ya", onYesSelected),
              const SizedBox(height: 20),
              _buildOutlinedButton("Hari Pertama", onFirstDaySelected),
              const SizedBox(height: 20),
              _buildOutlinedButton("Tidak", onNoSelected),
              const SizedBox(height: 40),

              _buildFilledButton("Teruskan", onContinueSelected),
            ],
          ),
        ),
      ),
    );
  }

  // Outlined button for options
  Widget _buildOutlinedButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.white, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.sanchez(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // Filled button for "Teruskan"
  Widget _buildFilledButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.pinkAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.sanchez(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
