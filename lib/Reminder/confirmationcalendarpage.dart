import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ConfirmationPopup extends StatelessWidget {
  final DateTime selectedDate; // Confirmed date
  final VoidCallback onClose; // Callback to close the popup
  final _storage = const FlutterSecureStorage(); // Secure Storage instance

  ConfirmationPopup({
    Key? key,
    required this.selectedDate,
    required this.onClose,
  }) : super(key: key);

  Future<void> _saveDateToStorage() async {
    String dateString = selectedDate.toIso8601String();
    await _storage.write(key: "selected_date", value: dateString);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 10),
        // Close Button at Top Right
        Align(
          alignment: Alignment.topRight,
          child: GestureDetector(
            onTap: onClose,
            child: const CircleAvatar(
              radius: 20,
              backgroundColor: Colors.pinkAccent,
              child: Icon(
                Icons.close,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),

        // Large Date Circle
        Container(
          width: 100,
          height: 100,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: Center(
            child: Text(
              "${selectedDate.day}",
              style: GoogleFonts.sanchez(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // "Haid Saya Bermula" Button
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 2),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 8,
                  backgroundColor: Colors.redAccent,
                ),
                const SizedBox(width: 8),
                Text(
                  "Haid saya bermula",
                  style: GoogleFonts.sanchez(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Next BSE Date
        Text(
          "Pemeriksaan BSE berikutnya:",
          style: GoogleFonts.sanchez(
            fontSize: 14,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 2),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 8,
                  backgroundColor: Colors.pinkAccent,
                ),
                const SizedBox(width: 8),
                Text(
                  "${selectedDate.add(const Duration(days: 7)).day} ${_monthName(selectedDate.add(const Duration(days: 7)).month)} ${selectedDate.year}",
                  style: GoogleFonts.sanchez(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 40),

        // Teruskan Button
        SizedBox(
          width: double.infinity, // Match card width
          height: 50,
          child: ElevatedButton(
            onPressed: () async {
              await _saveDateToStorage();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Tarikh berjaya disimpan!"),
                ),
              );
              onClose(); // Close popup after saving
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pinkAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text(
              "Teruskan",
              style: GoogleFonts.sanchez(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _monthName(int month) {
    const months = [
      "JANUARI",
      "FEBRUARI",
      "MAC",
      "APRIL",
      "MEI",
      "JUN",
      "JULAI",
      "OGOS",
      "SEPTEMBER",
      "OKTOBER",
      "NOVEMBER",
      "DISEMBER"
    ];
    return months[month - 1];
  }
}
