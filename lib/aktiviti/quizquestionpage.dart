import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'quizoptions.dart'; // Import the shared QuizOption definition

class QuizQuestionPage extends StatelessWidget {
  final String question;
  final String imagePath;
  final List<QuizOption> options;

  const QuizQuestionPage({
    Key? key,
    required this.question,
    required this.imagePath,
    required this.options,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Kuiz Fakta',
          style: GoogleFonts.sanchez(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              question,
              style: GoogleFonts.sanchez(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Image.asset(
              imagePath,
              height: 200,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options[index];
                  return ElevatedButton(
                    onPressed: () {
                      final snackBar = SnackBar(
                        content: Text(option.isCorrect ? 'Betul!' : 'Jawapan Salah!'),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                    },
                    child: Text(option.text),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
