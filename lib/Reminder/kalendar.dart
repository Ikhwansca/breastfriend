import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:breastfriend/HomePage/bottomnavigationbar.dart';
import 'package:breastfriend/Reminder/editcalendarpopup.dart';
import 'package:breastfriend/Reminder/rumusan.dart';
import 'package:breastfriend/Reminder/reminderstartpage.dart';
import 'package:breastfriend/Reminder/reminderyespage.dart';
import 'package:breastfriend/Reminder/reminderfirstday.dart';
import 'package:breastfriend/Reminder/reminderno.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:breastfriend/Reminder/reminderpage.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:breastfriend/HomePage/homepage.dart';
import 'package:breastfriend/Guidebook/bukupanduanpage.dart';
import 'package:breastfriend/BSE/bsepage.dart';
import 'package:breastfriend/aktiviti/aktivitiselection.dart';


class CalendarPage extends StatefulWidget {
  const CalendarPage({Key? key}) : super(key: key);

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  int currentMonth = DateTime.now().month;
  int currentYear = DateTime.now().year;
  int selectedIndex = 1;
  bool isSwitched = false; // Default: Off

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();


  DateTime? nextExpectedPeriodDate;
  List<Map<String, dynamic>> dynamicLegends = [];



  /// The date we saved as “first period day.”
  DateTime? savedDate;

  /// Recommended BSE days: 3, 4, 5 days after first period day
  List<DateTime> recommendedBSEDays = [];

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<String> monthNames = [
    "JANUARI", "FEBRUARI", "MAC", "APRIL", "MEI", "JUN",
    "JULAI", "OGOS", "SEPTEMBER", "OKTOBER", "NOVEMBER", "DISEMBER"
  ];

  final List<String> weekdays = ["M", "T", "W", "T", "F", "S", "S"];
  List<DateTime> bseHistoryDates = [];

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _loadBSEHistory();
    _loadSavedDate();
  }

  /// Load the first period day from Firestore or local storage
  Future<void> _loadSavedDate() async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot userDoc = await _firestore.collection('users').doc(user.uid).get();

        if (userDoc.exists && userDoc.data() != null) {
          Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
          if (userData['Waktu_haid_terkini'] != null) {
            DateTime date = DateTime.parse(userData['Waktu_haid_terkini']);
            _updateSavedDate(date);
            return;
          }
        }
      } catch (e) {
        print("Error loading data from Firebase: $e");
      }
    }

    // Fallback to local storage if Firebase data is not available
    String? dateString = await _storage.read(key: "selected_date");
    if (dateString != null) {
      DateTime date = DateTime.parse(dateString);
      _updateSavedDate(date);
    }
  }

  Future<void> _initializeNotifications() async {
    // Android Settings
    const AndroidInitializationSettings androidInitializationSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS Settings (Fixed: Removed `onDidReceiveLocalNotification`)
    const DarwinInitializationSettings iosInitializationSettings =
    DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    // Combined Initialization Settings
    final InitializationSettings initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // ✅ Request Notification Permission
    await _requestNotificationPermission();
  }


  /// ✅ Fix: Request Notification Permissions for iOS
  /// Request iOS & Android Notification Permissions
  Future<void> _requestNotificationPermission() async {
    PermissionStatus status = await Permission.notification.status;

    if (!status.isGranted) {
      await Permission.notification.request();
    }
  }





  void _updateLegend() {
    List<Map<String, dynamic>> newLegends = [];
    bool hasSavedDate = false;
    bool hasRecommendedBSE = false;
    bool hasExpectedPeriod = false;
    bool hasBSEHistory = false; // ✅ NEW: Track completed BSE history

    int totalDays = DateTime(currentYear, currentMonth + 1, 0).day;
    for (int day = 1; day <= totalDays; day++) {
      if (_isSavedDate(day, currentMonth, currentYear)) hasSavedDate = true;
      if (_isRecommendedBSEDate(day, currentMonth, currentYear)) hasRecommendedBSE = true;
      if (_isNextExpectedPeriodDate(day, currentMonth, currentYear)) hasExpectedPeriod = true;
      if (_isBSEHistoryDate(day, currentMonth, currentYear)) hasBSEHistory = true;  // ✅ Check for completed BSE
    }

    if (hasSavedDate) {
      newLegends.add({"text": "Hari Haid", "color": Colors.red.shade800});
    }
    if (hasRecommendedBSE) {
      newLegends.add({"text": "BSE Berikutnya", "color": Colors.pinkAccent});
    }
    if (hasExpectedPeriod) {
      newLegends.add({"text": "Haid Seterusnya dijangka", "color": Colors.orangeAccent});
    }
    if (hasBSEHistory) { // ✅ NEW: Add green legend for completed BSE
      newLegends.add({"text": "BSE Selesai", "color": Colors.greenAccent});
    }

    setState(() {
      dynamicLegends = newLegends;
    });
  }

  // Handle navigation bar item selection
  void _onNavItemSelected(int index) {
    if (index == 0) { // Navigate to Guidebook Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BukuPanduanPage(
            onItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else if (index == 1) { // Stay on Reminder/Calendar Page
      // Already on this page, do nothing or refresh if needed
      setState(() {
        selectedIndex = index;
      });
    } else if (index == 2) { // Navigate to HomePage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomePage(),
        ),
      );
    } else if (index == 3) { // Navigate to MyBSEPage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MyBSEPage(
            onNavItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else if (index == 4) { // Navigate to AktivitiSelection Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AktivitiSelection(
            onNavItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else {
      setState(() {
        selectedIndex = index;
      });
    }
  }

  void _updateReminderStatus(bool value) {
    print('Reminder status updated to: $value');

    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'Reminder': value,
      }).then((_) {
        print('Reminder updated in Firestore.');

        if (value) {
          _sendInstantNotification(); // 🔔 Send notification immediately
            // 📅 Schedule monthly notification
        } else {
          _cancelNotification();  // ❌ Cancel scheduled notifications
        }
      }).catchError((error) {
        print('Failed to update reminder in Firestore: $error');
      });
    }
  }




  Future<void> _sendInstantNotification() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'bse_instant_channel',
      'BSE Reminder Instant',
      channelDescription: 'Instant reminder for monthly breast self-examination',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails notificationDetails =
    NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      1, // Notification ID
      'Peringatan BSE',
      'Peringatan diaktifkan! Jangan lupa lakukan pemeriksaan kendiri bulan ini.',
      notificationDetails,
    );

    print("Instant reminder notification sent.");
  }




  Future<void> _cancelNotification() async {
    await flutterLocalNotificationsPlugin.cancel(0);
    print("Reminder notification canceled.");
  }






  /// Save date to Firestore and local storage
  void _saveDate(DateTime date) async {
    User? user = _auth.currentUser;

    if (user == null) {
      print("DEBUG: No authenticated user found.");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not authenticated')),
      );
      return;
    }

    print("DEBUG: Attempting to save date for user: ${user.uid}");
    print("DEBUG: Date to be saved: ${date.toIso8601String()}");

    try {
      await _firestore.collection('users').doc(user.uid).set({
        'Waktu_haid_terkini': date.toIso8601String(),
      }, SetOptions(merge: true));

      print("DEBUG: Date successfully saved to Firebase.");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Date saved successfully: ${date.toIso8601String()}')),
      );
    } catch (e) {
      print("ERROR: Failed to save date to Firebase: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save date: $e')),
      );
    }

    try {
      await _storage.write(key: "selected_date", value: date.toIso8601String());
      print("DEBUG: Date successfully saved locally.");
    } catch (e) {
      print("ERROR: Failed to save date locally: $e");
    }

    _updateSavedDate(date);
  }

  /// Updates local state: savedDate & recommendedBSEDays
  /// Updates local state: savedDate, recommendedBSEDays, and expectedNextPeriodDate
  void _updateSavedDate(DateTime date) {
    setState(() {
      savedDate = date;

      // Mark 3, 4, 5 days after the period day as recommended BSE days
      recommendedBSEDays = [
        date.add(const Duration(days: 3)),
        date.add(const Duration(days: 4)),
        date.add(const Duration(days: 5)),
      ];

      // Calculate the next expected period day (assuming 28-day cycle)
      nextExpectedPeriodDate = date.add(const Duration(days: 28));
    });

    _updateLegend();  // Update legend when data changes

    print("DEBUG: UI updated with new date: $savedDate");
    print("DEBUG: Recommended BSE days: $recommendedBSEDays");
    print("DEBUG: Next expected period date: $nextExpectedPeriodDate");
  }

  /// Helper to see if the day is the next expected period date.
  bool _isNextExpectedPeriodDate(int day, int month, int year) {
    if (nextExpectedPeriodDate == null) return false;
    return (nextExpectedPeriodDate!.day == day &&
        nextExpectedPeriodDate!.month == month &&
        nextExpectedPeriodDate!.year == year);
  }



  void _previousMonth() {
    setState(() {
      if (currentMonth == 1) {
        currentMonth = 12;
        currentYear--;
      } else {
        currentMonth--;
      }
    });
    _updateLegend();
  }

  void _nextMonth() {
    setState(() {
      if (currentMonth == 12) {
        currentMonth = 1;
        currentYear++;
      } else {
        currentMonth++;
      }
    });
    _updateLegend();
  }


  // Store completed BSE dates

  Future<void> _loadBSEHistory() async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        QuerySnapshot snapshot = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('BSE_Answers')
            .orderBy('timestamp', descending: true)
            .get();

        setState(() {
          bseHistoryDates = snapshot.docs.map((doc) {
            Timestamp timestamp = doc['timestamp'];
            return timestamp.toDate(); // Convert Firestore timestamp to DateTime
          }).toList();
        });

      } catch (e) {
        print("Error fetching BSE history: $e");
      }
    }
  }

  bool _isBSEHistoryDate(int day, int month, int year) {
    return bseHistoryDates.any((bseDate) =>
    bseDate.day == day && bseDate.month == month && bseDate.year == year);
  }



  Widget _buildLegend(String text, Color color) {
    return Row(
      children: [
        Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.sanchez(fontSize: 14, color: Colors.white),
        ),
      ],
    );
  }

  /// Helper to see if the calendar day is the first period day
  bool _isSavedDate(int day, int month, int year) {
    if (savedDate == null) return false;
    return (savedDate!.day == day &&
        savedDate!.month == month &&
        savedDate!.year == year);
  }

  /// Helper to see if the day is in [recommendedBSEDays].
  bool _isRecommendedBSEDate(int day, int month, int year) {
    for (final bseDay in recommendedBSEDays) {
      if (bseDay.day == day &&
          bseDay.month == month &&
          bseDay.year == year) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    int totalDays = DateTime(currentYear, currentMonth + 1, 0).day;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF3F3),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Kalendar",
          style: GoogleFonts.sanchez(
            fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(color: Color(0xFF3E3E3E)),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // Month and Year Selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _previousMonth,
                  icon: const Icon(Icons.arrow_left, color: Colors.white),
                ),
                Text(
                  "${monthNames[currentMonth - 1]}, $currentYear",
                  style: GoogleFonts.sanchez(
                    fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white,
                  ),
                ),
                IconButton(
                  onPressed: _nextMonth,
                  icon: const Icon(Icons.arrow_right, color: Colors.white),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Day Headers
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: weekdays
                    .map(
                      (day) => Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: GoogleFonts.sanchez(
                          fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                )
                    .toList(),
              ),
            ),

            const SizedBox(height: 5),

            // Calendar Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 42,  // 6 weeks, 7 days each = 42 slots
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemBuilder: (context, index) {
                  int firstDayOfMonth = DateTime(currentYear, currentMonth, 1).weekday - 1; // Adjust for zero-based index
                  int day = index - firstDayOfMonth + 1; // Calculate actual day number

                  bool isInMonth = day > 0 && day <= totalDays;

                  bool isSavedDay = false;
                  bool isRecommendedDay = false;
                  bool isExpectedPeriodDay = false;

                  if (isInMonth) {
                    isSavedDay = _isSavedDate(day, currentMonth, currentYear);
                    isRecommendedDay = _isRecommendedBSEDate(day, currentMonth, currentYear);
                    isExpectedPeriodDay = _isNextExpectedPeriodDate(day, currentMonth, currentYear);
                  }

                  return Container(
                    decoration: BoxDecoration(
                      color: isInMonth
                          ? (_isBSEHistoryDate(day, currentMonth, currentYear)
                          ? Colors.transparent  // Transparent for BSE history (will show icon)
                          : isSavedDay
                          ? Colors.transparent  // Transparent for period day (will show water droplet)
                          : isRecommendedDay
                          ? Colors.transparent  // Transparent for BSE reminder (will show BSE icon)
                          : isExpectedPeriodDay
                          ? Colors.orangeAccent  // Expected next period day
                          : Colors.white)  // Regular days
                          : Colors.transparent,  // Hide days outside month
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: isInMonth
                          ? (_isBSEHistoryDate(day, currentMonth, currentYear)
                          ? Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.greenAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Image.asset('assets/icon/bseicon.png', width: 30, height: 30),
                              ],
                            )
                          : isSavedDay
                          ? Icon(Icons.water_drop, color: Colors.red.shade800, size: 30)
                          : isRecommendedDay
                          ? Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.pinkAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Image.asset('assets/icon/bseicon.png', width: 30, height: 30),
                              ],
                            )
                          : Text(
                              "$day",
                              style: GoogleFonts.sanchez(
                                fontWeight: FontWeight.bold,
                                color: isExpectedPeriodDay ? Colors.white : Colors.black,
                              ),
                            ))
                          : const SizedBox(),  // Hide days not in the month
                    ),
                  );
                },
              ),
            ),

            // Legend Section (moved from top to below calendar)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Maklumat:",
                    style: GoogleFonts.sanchez(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.water_drop, color: Colors.red.shade800, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "Tempoh Haid",
                        style: GoogleFonts.sanchez(fontSize: 14, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Colors.pinkAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Image.asset('assets/icon/bseicon.png', width: 15, height: 15),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Hari BSE (Disyorkan)",
                        style: GoogleFonts.sanchez(fontSize: 14, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Colors.greenAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Image.asset('assets/icon/bseicon.png', width: 15, height: 15),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "BSE Selesai",
                        style: GoogleFonts.sanchez(fontSize: 14, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Colors.orangeAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Jangkaan Haid Seterusnya",
                        style: GoogleFonts.sanchez(fontSize: 14, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),


            // Buttons Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        //RumusanPopup.showPopup(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReminderFirstPage(
                              onYesSelected: () {
                                // Logic for "Ya" button
                                print("User selected: Ya");
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ReminderYesPage(
                                    ),
                                  ),
                                );
                              },
                              onFirstDaySelected: () {
                                // Logic for "Hari Pertama" button
                                print("User selected: Hari Pertama");
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const ReminderFirstDayPage(),
                                  ),
                                );
                              },
                              onNoSelected: () {
                                // Logic for "Tidak" button
                                print("User selected: Tidak");
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ReminderNoPage(
                                    ),
                                  ),
                                );
                              },
                              onContinueSelected: () {
                                // Logic for "Teruskan" button
                                print("User selected: Teruskan");
                              },
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: Text(
                        "Kemaskini Waktu Haid",
                        style: GoogleFonts.sanchez(
                          fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 5),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    isSwitched = !isSwitched;
                  });
                  _updateReminderStatus(isSwitched);
                },
                child: Container(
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
                              style: GoogleFonts.sanchez(fontSize: 18, fontWeight: FontWeight.w500),
                            ),
                            // Here is the Row containing both the Switch and the “Ya” or “Tidak” text
                            Row(
                              children: [
                                Switch(
                                  value: isSwitched,
                                  activeColor: Colors.pinkAccent,
                                  onChanged: (value) {
                                    setState(() {
                                      isSwitched = value;
                                    });
                                    _updateReminderStatus(value);
                                  },
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isSwitched ? 'Ya' : 'Tidak',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    // Green if isSwitched == true, Red otherwise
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
              ),
            ),
          ],
        ),
      ),
    ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: selectedIndex,
        onItemSelected: _onNavItemSelected,
      ),
    );
  }
}
