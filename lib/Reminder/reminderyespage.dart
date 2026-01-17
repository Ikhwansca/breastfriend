import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:breastfriend/Reminder/kalendar.dart'; // Import your calendar page
import 'package:breastfriend/Reminder/editcalendarpopup.dart';

class ReminderYesPage extends StatefulWidget {
  const ReminderYesPage({Key? key}) : super(key: key);

  @override
  _ReminderYesPageState createState() => _ReminderYesPageState();
}

class _ReminderYesPageState extends State<ReminderYesPage> {
  DateTime? selectedDate;
  bool isReminderEnabled = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Helper to format the selected date for display
  String get formattedSelectedDate {
    if (selectedDate != null) {
      return DateFormat('dd MMMM yyyy', 'ms').format(selectedDate!);
    }
    return "Pilih Tarikh";
  }

  // Calculate best checkup time (3-5 days after the selected date)
  String get bestCheckupTime {
    if (selectedDate != null) {
      final day3 = selectedDate!.add(const Duration(days: 3));
      final day5 = selectedDate!.add(const Duration(days: 5));
      return "${DateFormat('dd MMMM yyyy', 'ms').format(day3)} - ${DateFormat('dd MMMM yyyy', 'ms').format(day5)}";
    }
    return "--"; // Default when no date is selected
  }

  /// 🔹 Save Haid data under `haid_history` collection
  Future<void> _saveHaidHistory(DateTime haidDate) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).collection('haid_history').add({
        'haid_date': DateFormat('yyyy-MM-dd').format(haidDate), // Store full date
        'month': DateFormat('MMMM').format(haidDate), // Store month name
        'year': haidDate.year, // Store year
        'timestamp': FieldValue.serverTimestamp(), // Save timestamp
      });

      debugPrint("✅ Haid data saved in `haid_history` collection.");
    }
  }


  // Function to update the selected date and trigger UI refresh
  void _updateSelectedDate(DateTime date) {
    setState(() {
      selectedDate = date;
    });

    _saveDateToFirebase(date);
  }

  // Function to toggle reminder state and update Firebase
  void _toggleReminder(bool value) async {
    setState(() {
      isReminderEnabled = value;
    });

    await _saveReminderToFirebase(value);
  }

  // Save the selected date to Firestore
  /// 🔹 Save the selected date to Firestore AND `haid_history`
  Future<void> _saveDateToFirebase(DateTime date) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).set(
        {'Waktu_haid_terkini': date.toIso8601String()},
        SetOptions(merge: true),
      );

      // ✅ Save Haid history
      await _saveHaidHistory(date);

      debugPrint("✅ Date saved to Firebase: $date");
    }
  }


  // Save reminder toggle status to Firestore
  Future<void> _saveReminderToFirebase(bool reminderStatus) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'Reminder': reminderStatus,
      });
      debugPrint("Reminder status updated to Firebase: $reminderStatus");
    }
  }

  // Navigate to Calendar Page (Kalendar.dart)
  void _navigateToCalendar() {
    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Sila pilih tarikh terlebih dahulu"),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const CalendarPage()),
          (Route<dynamic> route) => false, // Removes all routes
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3E3E3E), // Dark background color
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // "YA" Button
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    "YA",
                    style: GoogleFonts.sanchez(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Instruction Text
              Text(
                "Nyatakan hari pertama anda",
                style: GoogleFonts.sanchez(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Date Selection Button
              GestureDetector(
                onTap: () {
                  EditCalendarPopup.showPopup(context, _updateSelectedDate);
                },
                child: _buildDateButton(formattedSelectedDate),
              ),
              const SizedBox(height: 30),

              // Best Checkup Time
              Text(
                "Waktu terbaik untuk pemeriksaan",
                style: GoogleFonts.sanchez(
                  fontSize: 16,
                  fontWeight: FontWeight.normal,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),

              // Date Display
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 8,
                      backgroundColor: Colors.pinkAccent,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      bestCheckupTime,
                      style: GoogleFonts.sanchez(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Reminder Toggle Section
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 50, color: Colors.black87),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Ingatkan saya untuk pemeriksaan bulanan?",
                            style: GoogleFonts.sanchez(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Row(
                            children: [
                              Switch(
                                value: isReminderEnabled,
                                activeColor: Colors.pinkAccent,
                                onChanged: _toggleReminder,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isReminderEnabled ? 'Ya' : 'Tidak',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: isReminderEnabled ? Colors.green : Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Continue Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _navigateToCalendar,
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
          ),
        ),
      ),
    );
  }

  // Helper to build date selection button
  Widget _buildDateButton(String label) {
    return Container(
      width: 180,
      height: 50,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 2),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Center(
        child: Text(
          label,
          style: GoogleFonts.sanchez(
            fontSize: 16,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
