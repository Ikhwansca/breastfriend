import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';  // Uncomment if using Firestore
import 'package:firebase_auth/firebase_auth.dart';
import 'package:breastfriend/Reminder/kalendar.dart';// Uncomment if using FirebaseAuth

class ReminderFirstDayPage extends StatefulWidget {
  const ReminderFirstDayPage({Key? key}) : super(key: key);

  @override
  _ReminderFirstDayPageState createState() => _ReminderFirstDayPageState();
}

class _ReminderFirstDayPageState extends State<ReminderFirstDayPage> {
  // Toggle for "Ingatkan saya untuk pemeriksaan bulanan?"
  bool isSwitched = false;

  // Store the user's "first day" of period; default to "today"
  DateTime firstPeriodDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  /// Example: Load user data from Firestore (optional)
  Future<void> _loadUserData() async {
    // If you want to load existing data from Firestore, do it here.
    // For example:

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data();
        // If user had a 'Reminder' field:
        isSwitched = data?['Reminder'] ?? false;

        // If user had 'Waktu_haid_terkini':
        if (data?['Waktu_haid_terkini'] != null) {
          firstPeriodDay = DateTime.parse(data!['Waktu_haid_terkini']);
        }
      }
    }
    setState(() {});
  }

  /// Save or update the reminder status (isSwitched) in Firestore
  Future<void> _updateReminderStatus(bool value) async {
    // Example logic:
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({'Reminder': value});
    }
    debugPrint("Reminder status updated to: $value");
  }

  /// Force-set the first period day to today and save to Firestore
  /// 🔹 Update Haid to Today and Save to `haid_history`
  Future<void> _updateHaidToToday() async {
    DateTime newDate = DateTime.now();
    setState(() {
      firstPeriodDay = newDate;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({'Waktu_haid_terkini': newDate.toIso8601String()},
          SetOptions(merge: true));

      // ✅ Save this Haid record in `haid_history`
      await _saveHaidHistory(newDate);
    }

    debugPrint("✅ New first period day saved: $newDate");

    // Navigate to CalendarPage
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const CalendarPage()),
          (Route<dynamic> route) => false,
    );
  }

  /// 🔹 Save period data in Firestore under a separate collection (NEW FEATURE)
  Future<void> _saveHaidHistory(DateTime haidDate) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('haid_history') // ✅ Save under "haid_history"
          .add({
        'haid_date': DateFormat('yyyy-MM-dd').format(haidDate), // Store date
        'month': DateFormat('MMMM').format(haidDate), // Store month name
        'year': haidDate.year, // Store year
        'timestamp': FieldValue.serverTimestamp(), // Save timestamp
      });

      debugPrint("✅ Haid data saved in 'haid_history' collection.");
    }
  }



  @override
  Widget build(BuildContext context) {
    // Calculate recommended exam range: day 3 to 5
    final DateTime day3 = firstPeriodDay.add(const Duration(days: 3));
    final DateTime day5 = firstPeriodDay.add(const Duration(days: 5));

    // Format for display
    final String date3 = DateFormat('dd MMM yyyy').format(day3);
    final String date5 = DateFormat('dd MMM yyyy').format(day5);

    return Scaffold(
      backgroundColor: const Color(0xFF3E3E3E),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // "FIRST DAY" Container
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      "HARI\nPERTAMA",
                      style: GoogleFonts.sanchez(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Instruction Text
                Text(
                  "waktu terbaik untuk melakukan pemeriksaan kendiri",
                  style: GoogleFonts.sanchez(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),

                // Show 3–5 day range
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
                        "$date3 – $date5",
                        style: GoogleFonts.sanchez(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Toggle for "Ingatkan saya untuk pemeriksaan bulanan?"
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
                                  value: isSwitched,
                                  activeColor: Colors.pinkAccent,
                                  onChanged: (value) async {
                                    setState(() {
                                      isSwitched = value;
                                    });
                                    await _updateReminderStatus(value);
                                  },
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isSwitched ? 'Ya' : 'Tidak',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: isSwitched ? Colors.green : Colors.red,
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

                // "Kemaskini Tarikh Haid" Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      // Force-set the period day to "today"
                      await _updateHaidToToday();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25), // Pill shape
                        side: const BorderSide(color: Colors.white, width: 2),
                      ),
                    ),
                    child: Text(
                      "Kemaskini Tarikh Haid",
                      style: GoogleFonts.sanchez(
                        fontSize: 16,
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
      ),
    );
  }
}
