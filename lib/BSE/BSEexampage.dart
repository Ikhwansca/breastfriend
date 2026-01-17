import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/BSE/Questionnaire.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class BSEPage extends StatelessWidget {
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
                    "Apa hasil pemeriksaan anda?",
                    style: GoogleFonts.sanchez(
                      color: Colors.black, // Adjust text color for visibility
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  // Buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white, // Button background color
                        foregroundColor: Colors.black, // Button text color
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(color: Colors.black, width: 1),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: Size(screenWidth, 50), // Full-width button
                      ),
                      onPressed: () async {
                        User? user = FirebaseAuth.instance.currentUser;
                        if (user != null) {
                          try {
                            final FirebaseFirestore firestore = FirebaseFirestore.instance;

                            // Save predefined answers
                            await firestore.collection('users').doc(user.uid).collection('BSE_Answers').add({
                              'timestamp': FieldValue.serverTimestamp(),
                              'answers': [
                                {
                                  'question': 'Apa hasil pemeriksaan anda?',
                                  'answer': 'TIADA PERUBAHAN',
                                }
                              ],
                            });

                            print("TIADA PERUBAHAN response saved to Firebase.");

                            // Show confirmation dialog
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Berjaya!"),
                                content: const Text("Jawapan anda telah disimpan."),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context); // Close dialog
                                      Navigator.pop(context); // Go back to the previous screen
                                    },
                                    child: const Text("OK"),
                                  ),
                                ],
                              ),
                            );
                          } catch (e) {
                            print("Error saving TIADA PERUBAHAN to Firebase: $e");

                            // Show error message
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Ralat"),
                                content: const Text("Terdapat masalah semasa menyimpan data. Sila cuba lagi."),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("OK"),
                                  ),
                                ],
                              ),
                            );
                          }
                        } else {
                          print("User not logged in.");
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Peringatan"),
                              content: const Text("Sila log masuk untuk menyimpan jawapan."),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("OK"),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      child: Text(
                        "TIADA PERUBAHAN",
                        style: GoogleFonts.sanchez(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white, // Button background color
                        foregroundColor: Colors.black, // Button text color
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(color: Colors.black, width: 1),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: Size(screenWidth, 50), // Full-width button
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => QuestionnairePage()), // Navigate to BSEChangePage
                        );
                      },
                      child: Text(
                        "SAYA PERASAN PERUBAHAN",
                        style: GoogleFonts.sanchez(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white, // Button background color
                        foregroundColor: Colors.black, // Button text color
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(color: Colors.black, width: 1),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: Size(screenWidth, 50), // Full-width button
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
                  ),
                ],
              ),
            ),
            // Back button in the top-left corner
            Positioned(
              top: 40, // Distance from the top
              left: 16, // Distance from the left
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context); // Navigate back
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.1), // Slightly transparent background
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
    );
  }
}
