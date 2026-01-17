import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/HomePage/bottomnavigationbar.dart';
import 'package:breastfriend/Reminder/kalendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:breastfriend/BSE/BSEexampage.dart';
import 'package:breastfriend/globals.dart';
import 'package:breastfriend/BSE/BSEHistory.dart';
import 'package:breastfriend/Reminder/reminderservices.dart';
import 'package:breastfriend/Reminder/editcalendarpopup.dart';
import 'package:breastfriend/BSE/panduanBSE.dart';
import 'package:breastfriend/HomePage/homepage.dart';
import 'package:breastfriend/Reminder/sejarahhaid.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:breastfriend/Guidebook/bukupanduanpage.dart';
import 'package:breastfriend/BSE/bsepage.dart';
import 'package:breastfriend/aktiviti/aktivitiselection.dart';
import 'package:breastfriend/utils/skeleton_loading.dart';
class ReminderPage extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const ReminderPage({
    Key? key,
    this.selectedIndex = 1,
    required this.onItemSelected,
  }) : super(key: key);

  @override
  _ReminderPageState createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {

  final NotificationService _notificationService = NotificationService();
  bool isSwitched = false; // Default state
  bool _isLoading = true;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  DateTime? nextBSEDate;
  String buttonText = "Pemeriksaan Kendiri";
  Color buttonColor = Colors.white;
  List<DateTime> bseHistoryDates = [];
  int _selectedIndex = 1; // Reminder page is index 1

  //language etting

  void _onNavItemSelected(int index) {
    if (index == 0) {
      // Navigate to Guidebook Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BukuPanduanPage(
            onItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else if (index == 1) {
      // Already on Reminder page, just update state
      setState(() {
        _selectedIndex = index;
      });
    } else if (index == 2) {
      // Navigate to HomePage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomePage(),
        ),
      );
    } else if (index == 3) {
      // Navigate to BSE Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MyBSEPage(
            onNavItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else if (index == 4) {
      // Navigate to Activity Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AktivitiSelection(
            onNavItemSelected: _onNavItemSelected,
          ),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _notificationService.initializeNotifications();
    _fetchReminderStatus();
    _fetchNextBSEDate();
    _notificationService.monitorReminderChanges();
  }






  Future<void> _updateWaktuHaidTerkiniInFirestore(DateTime date) async {
    User? user = _auth.currentUser;
    if (user != null) {
      final docRef = _firestore.collection('users').doc(user.uid);
      await docRef.set(
        {'Waktu_haid_terkini': date.toIso8601String()},
        SetOptions(merge: true),
      );
      // Re-fetch so nextBSEDate is updated
      await _fetchNextBSEDate();
      setState(() {});
    }
  }

  Future<void> _updateReminderStatus(bool value) async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        await _firestore.collection('users').doc(user.uid).update({
          'Reminder': value,
        });

        if (value) {
          // ✅ Use sendInstantNotification instead
          await _notificationService.sendInstantNotification();
        } else {
          await _notificationService.cancelReminderNotification();
        }

        print("Reminder updated to: ${value ? 'Ya' : 'Tidak'}");
      } catch (e) {
        print("Error updating reminder status: $e");
      }
    }
  }

  Future<void> _fetchNextBSEDate() async {
    User? user = _auth.currentUser;
    if (user != null) {
      final docRef = _firestore.collection('users').doc(user.uid);
      DocumentSnapshot userDoc = await docRef.get();

      if (!userDoc.exists) {
        // If the doc somehow didn’t exist yet, set defaults
        await docRef.set({
          'Reminder': false,
          'Waktu_haid_terkini': null,
        });
        nextBSEDate = null;
      } else {
        final data = userDoc.data() as Map<String, dynamic>? ?? {};

        if (!data.containsKey('Waktu_haid_terkini')) {
          // Field doesn’t exist — set it
          await docRef.set({'Waktu_haid_terkini': null}, SetOptions(merge: true));
          nextBSEDate = null;
        } else {
          // Field exists, might still be null
          final waktuHaid = data['Waktu_haid_terkini'];
          if (waktuHaid != null) {
            DateTime periodDate = DateTime.parse(waktuHaid);
            DateTime calculatedNextBSE = periodDate.add(const Duration(days: 7));
            nextBSEDate = calculatedNextBSE;
            _updateButtonAppearance();
          } else {
            nextBSEDate = null; // If it's explicitly null
          }
        }
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _updateButtonAppearance() async {
    final bool isMalay = globals.appLanguage == 'Bahasa Melayu'; // Ensure localization
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      // Fetch "Waktu_haid_terkini" from Firestore
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists && userDoc.data() != null) {
        var userData = userDoc.data() as Map<String, dynamic>;
        String? haidDateStr = userData['Waktu_haid_terkini'];

        if (haidDateStr != null) {
          DateTime firstPeriodDate = DateTime.parse(haidDateStr);
          DateTime today = DateTime.now();

          // Normalize dates to remove the time component
          DateTime todayDateOnly = DateTime(today.year, today.month, today.day);
          DateTime firstPeriodDateOnly = DateTime(firstPeriodDate.year, firstPeriodDate.month, firstPeriodDate.day);

          // Calculate the self-exam window (3-5 days after the first period day)
          DateTime examStartDate = firstPeriodDateOnly.add(const Duration(days: 3));
          DateTime examEndDate = firstPeriodDateOnly.add(const Duration(days: 5));

          setState(() {
            if (todayDateOnly.isAfter(examStartDate.subtract(const Duration(days: 1))) &&
                todayDateOnly.isBefore(examEndDate.add(const Duration(days: 1)))) {
              // Today is within the 3-5 day self-exam window
              buttonText = isMalay ? "Pemeriksaan Kendiri Hari Ini!" : "Self-Examination Today!";
              buttonColor = Colors.pinkAccent;
            } else if (todayDateOnly.isBefore(examStartDate)) {
              // Calculate days left until the start of the self-exam window
              int daysLeft = examStartDate.difference(todayDateOnly).inDays;

              buttonText = isMalay
                  ? "Pemeriksaan Kendiri: ${daysLeft > 0 ? daysLeft : 1} Hari"
                  : "Self-Examination: ${daysLeft > 0 ? daysLeft : 1} Days";
              buttonColor = Colors.white;
            } else {
              // The self-exam window has passed, prompt user to update their period start date
              buttonText = isMalay ? "Kemas kini Waktu Haid" : "Update Period Date";
              buttonColor = Colors.grey;
            }
          });
        } else {
          // If "Waktu_haid_terkini" is null, prompt the user to set their period start date
          setState(() {
            buttonText = isMalay ? "Set Tarikh Haid" : "Set Period Date";
            buttonColor = Colors.grey;
          });
        }
      } else {
        setState(() {
          buttonText = isMalay ? "Set Tarikh Haid" : "Set Period Date";
          buttonColor = Colors.grey;
        });
      }
    }
  }









  Future<void> _fetchReminderStatus() async {
    User? user = _auth.currentUser;
    if (user != null) {
      final docRef = _firestore.collection('users').doc(user.uid);
      DocumentSnapshot userDoc = await docRef.get();

      if (!userDoc.exists) {
        // Document doesn’t exist — create it with defaults
        await docRef.set({
          'Reminder': false,
          'Waktu_haid_terkini': null,
        });
        setState(() {
          isSwitched = false;
        });
      } else {
        // Document exists
        final data = userDoc.data() as Map<String, dynamic>? ?? {};

        if (!data.containsKey('Reminder')) {
          // Field doesn’t exist — set default
          await docRef.set({'Reminder': false}, SetOptions(merge: true));
          setState(() {
            isSwitched = false;
          });
        } else {
          setState(() {
            isSwitched = data['Reminder'] ?? false;
          });
        }
      }
    }
  }




  // Build skeleton loading placeholder for reminder page
  Widget _buildReminderSkeleton() {
    return SingleChildScrollView(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF3F3), Color(0xFFFDEDE5)],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Reminder info box skeleton
            ShimmerEffect(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Switch container skeleton
            ShimmerEffect(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const SkeletonCircle(size: 50),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            SkeletonLine(width: 200, height: 18),
                            SizedBox(height: 12),
                            SkeletonLine(width: 100, height: 24),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Grid skeleton
            ShimmerEffect(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: List.generate(
                    4,
                    (index) => Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          SkeletonCircle(size: 70),
                          SizedBox(height: 10),
                          SkeletonLine(width: 100, height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // BSE Guide banner skeleton
            ShimmerEffect(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  height: 240,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(36),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardButton({
    required String label,
    required String imagePath,
    required VoidCallback onTap,
    bool isDisabled = false, // <-- NEW PARAM
  }) {
    return GestureDetector(
      onTap: () {
        if (isDisabled) {
          // Instead of SnackBar, show the popup
          EditCalendarPopup.showPopup(context, (DateTime selectedDate) {
            _updateWaktuHaidTerkiniInFirestore(selectedDate);
          });
        } else {
          onTap();
        }
      },
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          // GRAY if disabled, otherwise WHITE
          color: isDisabled ? Colors.grey[300] : Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Image.asset(
                imagePath,
                height: 70,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.sanchez(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {

    final bool isMalay = globals.appLanguage == 'Bahasa Melayu'; // Detect language

    final String bseBestTimeText = isMalay
        ? "Masa terbaik untuk melakukan pemeriksaan sendiri payudara adalah kira-kira 3 hingga 5 hari selepas permulaan haid anda.\n\n"
        "Pada waktu ini dalam kitaran haid, payudara biasanya kurang sensitif atau bengkak, menjadikannya lebih mudah untuk mengesan sebarang perubahan yang luar biasa."
        : "The best time to perform breast self-examination is about 3 to 5 days after the start of your period.\n\n"
        "During this time in the menstrual cycle, the breasts are usually less sensitive or swollen, making it easier to detect any unusual changes.";

// Localized text for buttons, titles, etc.
    final String pageTitle = isMalay ? "Peringatan" : "Reminder";
    final String reminderQuestion = isMalay ? "Ingatkan saya untuk pemeriksaan bulanan?" : "Remind me for monthly examination?";
    final String calendarLabel = isMalay ? "Kalendar" : "Calendar";
    final String periodHistoryLabel = isMalay ? "Sejarah Hari Haid Anda" : "Your Period History";
    final String bseHistoryLabel = isMalay ? "Sejarah BSE Anda" : "Your BSE History";
    final String bseGuideLabel = isMalay ? "Panduan BSE" : "BSE Guide";
    final String backButtonText = isMalay ? "Kembali" : "Back";

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF3F3),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => HomePage()),
          ),
        ),
        title: Text(
          pageTitle,
          style: GoogleFonts.sanchez(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),

        centerTitle: true,
      ),
      body: _isLoading
          ? _buildReminderSkeleton()
          : SingleChildScrollView(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFF3F3),
                Color(0xFFFDEDE5),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.warning_amber_rounded, color: Colors.yellow, size: 30),
                              const SizedBox(width: 10),
                              Text(
                                isMalay ? 'Peringatan' : 'Reminder', // Uses localized text
                                style: GoogleFonts.sanchez(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white, // Set text color to black
                                ),
                              ),
                            ],
                          ),

                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        bseBestTimeText, // ✅ Uses localized text
                        textAlign: TextAlign.justify,
                        style: GoogleFonts.sanchez(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                        ),
                      ),

                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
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
                                reminderQuestion, // Uses localized text
                                style: GoogleFonts.sanchez(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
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
                                    isSwitched ? (isMalay ? 'Ya' : 'Yes') : (isMalay ? 'Tidak' : 'No'),  // ✅ Localized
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
                ),
              ),

              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: GridView.count(
                  shrinkWrap: true,  // Prevent scrolling inside SingleChildScrollView
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _buildCardButton(
                      label: buttonText,
                      imagePath: 'assets/icon/bseicon.png',
                      isDisabled: nextBSEDate == null,  // <--- NEW
                      onTap: () {
                        if (nextBSEDate != null) {
                          DateTime today = DateTime.now();
                          Duration difference = nextBSEDate!.difference(today);

                          print("DEBUG: Current app language is $appLanguage");
                          if (difference.inDays > 0) {
                            // Language-based message selection
                            String title = appLanguage == 'Bahasa Melayu' ? "Pemeriksaan Awal" : "Early Examination";
                            String content = appLanguage == 'Bahasa Melayu'
                                ? "Kami perasan anda ingin melakukan PEMERIKSAAN KENDIRI lebih awal daripada tarikh yang disyorkan. Teruskan?"
                                : "We noticed that you want to do a SELF-EXAMINATION earlier than the recommended date. Proceed?";
                            String cancelText = appLanguage == 'Bahasa Melayu' ? "Batal" : "Cancel";
                            String proceedText = appLanguage == 'Bahasa Melayu' ? "Teruskan" : "Proceed";

                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(
                                  title,
                                  style: GoogleFonts.sanchez(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                content: Text(
                                  content,
                                  style: GoogleFonts.sanchez(fontSize: 16),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context); // Close dialog
                                    },
                                    child: Text(
                                      cancelText,
                                      style: GoogleFonts.sanchez(fontSize: 16, color: Colors.red),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);  // Close dialog
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => BSEPage()),
                                      );
                                    },
                                    child: Text(
                                      proceedText,
                                      style: GoogleFonts.sanchez(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          } else {
                            // Proceed to BSEPage if it's the right date or later
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => BSEPage()),
                            );
                          }
                        } else {
                          // Handle case where no date is set
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                appLanguage == 'Bahasa Melayu' ? 'Tarikh tidak tersedia.' : 'Date not available.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    _buildCardButton(
                      label: calendarLabel,  // Uses localized text
                      imagePath: 'assets/icon/calendar.png',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const CalendarPage()),
                        );
                      },
                    ),

                    _buildCardButton(
                      label: periodHistoryLabel,  // Uses localized text
                      imagePath: 'assets/icon/guide.png',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) =>  SejarahHaidPage()),
                        );
                      },
                    ),

                    _buildCardButton(
                      label: bseHistoryLabel,  // Uses localized text
                      imagePath: 'assets/icon/clock.png',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) =>  SejarahBSEPage()),
                        );
                      },
                    ),




                  ],
                ),
              ),

              // << GridView code ends here >>

              const SizedBox(height: 20),
// NEW CLICKABLE CONTAINER
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PanduanBSEPage()),
                );
              },
              child: Container(
                // Set a fixed height if you prefer, e.g. height: 120,
                height: 240,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(36),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  // Use your asset as the background image
                  image: DecorationImage(
                    image: AssetImage(
                      globals.appLanguage == 'Bahasa Melayu'
                          ? 'assets/MYBSE_ENGLISH_MALAY/4.png' // Malay version
                          : 'assets/MYBSE_ENGLISH_MALAY/9.png', // English version
                    ),
                    fit: BoxFit.contain, // or BoxFit.fill, BoxFit.contain, etc.
                  ),

                ),
              ),
            ),
          ),




          ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onItemSelected: _onNavItemSelected,
      ),
    );
  }
}
