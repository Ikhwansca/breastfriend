import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class QuizPageMultiplayer extends StatelessWidget {
  const QuizPageMultiplayer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Kuiz Fakta - Multiplayer',
          style: GoogleFonts.sanchez(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Center(
        child: Text(
          'Multiplayer quiz coming soon!',
          style: GoogleFonts.sanchez(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
