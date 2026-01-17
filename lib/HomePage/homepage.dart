import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/HomePage/bottomnavigationbar.dart';
import 'package:breastfriend/Reminder/reminderpage.dart';
import 'package:breastfriend/Reminder/kalendar.dart';
import 'package:breastfriend/Guidebook/bukupanduanpage.dart';
import 'package:breastfriend/aktiviti/aktivitiselection.dart';
import 'package:breastfriend/BSE/bsepage.dart';
import 'package:breastfriend/Profilepicture/profilepicture.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:breastfriend/HomePage/menu_page.dart';
import 'package:breastfriend/HomePage/carrouselslider.dart';
import 'package:breastfriend/HomePage/carrouselslider1.dart';
import 'package:breastfriend/HomePage/task_page.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:breastfriend/utils/skeleton_loading.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  int _selectedIndex = 2; // Default to Home page
  String _profileImage = 'assets/icon/female.png';
  String _userName = 'Guest';
  String _userLanguage = 'English'; // Default to English
  DateTime? nextBSEDate;
  int _educationTabIndex = 0; // For education section tabs
  bool _hasDoneBSEThisMonth =
      false; // Track if BSE was done in recommended days
  bool _isLoading = true; // Track initial loading state

  // For landscape mode - track current page in right panel
  Widget? _landscapeRightContent;

  // Responsive helper methods
  double getResponsiveText(BuildContext context, double baseSize) {
    double screenWidth = MediaQuery.of(context).size.width;
    double scaleFactor = screenWidth / 375.0; // Base on iPhone 11 width
    return (baseSize * scaleFactor).clamp(baseSize * 0.8, baseSize * 1.2);
  }

  double getResponsiveIcon(BuildContext context, double baseSize) {
    double screenWidth = MediaQuery.of(context).size.width;
    double scaleFactor = screenWidth / 375.0;
    return (baseSize * scaleFactor).clamp(baseSize * 0.8, baseSize * 1.3);
  }

  double getResponsivePadding(BuildContext context, double basePadding) {
    double screenWidth = MediaQuery.of(context).size.width;
    double scaleFactor = screenWidth / 375.0;
    return (basePadding * scaleFactor)
        .clamp(basePadding * 0.7, basePadding * 1.3);
  }

  double getResponsiveHeight(BuildContext context, double baseHeight) {
    double screenHeight = MediaQuery.of(context).size.height;
    double scaleFactor = screenHeight / 812.0; // Base on iPhone 11 height
    return (baseHeight * scaleFactor).clamp(baseHeight * 0.8, baseHeight * 1.2);
  }

  // Check if device is in landscape mode
  bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  // Navigate to a page - in landscape mode, update right panel; in portrait, navigate normally
  void _navigateToPage(Widget page, {bool useFullScreen = false}) {
    if (isLandscape(context) && !useFullScreen) {
      // In landscape mode, update only the right panel
      setState(() {
        _landscapeRightContent = page;
      });
    } else {
      // In portrait mode or when forced, navigate normally
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => page),
      ).then((_) {
        // Refresh BSE status and language when returning
        _checkBSEStatus();
        if (_userLanguage != globals.appLanguage) {
          setState(() {
            _userLanguage = globals.appLanguage;
          });
        }
      });
    }
  }

  // Reset right panel to show home content (for landscape mode)
  void _showHomeContent() {
    setState(() {
      _landscapeRightContent = null;
    });
  }

  void _onCarouselCardTap(String image1, String image2) {
    // Handle carousel card tap - can navigate to detail page or show dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(image1),
            const SizedBox(height: 10),
            Image.asset(image2),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: GoogleFonts.sanchez(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await _loadLanguagePreference();
    await Future.wait([
      _fetchUserData(),
      _fetchNextBSEDate(),
    ]);
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sync language from globals when returning to this page
    if (_userLanguage != globals.appLanguage) {
      setState(() {
        _userLanguage = globals.appLanguage;
      });
    }
  }

  // Load language preference from secure storage
  Future<void> _loadLanguagePreference() async {
    String? savedLanguage = await _secureStorage.read(key: 'language');
    setState(() {
      _userLanguage = savedLanguage ?? globals.appLanguage;
      globals.appLanguage = _userLanguage;
    });
  }

  bool _isInBSEWindow() {
    if (nextBSEDate == null) return false;

    DateTime periodDate = nextBSEDate!.subtract(const Duration(days: 7));
    DateTime bseDay1 = periodDate.add(const Duration(days: 3));
    DateTime bseDay3 = periodDate.add(const Duration(days: 5));

    DateTime today = DateTime.now();
    DateTime todayOnly = DateTime(today.year, today.month, today.day);
    DateTime bseDay1Only = DateTime(bseDay1.year, bseDay1.month, bseDay1.day);
    DateTime bseDay3Only = DateTime(bseDay3.year, bseDay3.month, bseDay3.day);

    // Check if today is within the BSE window (day 3, 4, or 5)
    return (todayOnly.isAtSameMomentAs(bseDay1Only) ||
            todayOnly.isAfter(bseDay1Only)) &&
        (todayOnly.isAtSameMomentAs(bseDay3Only) ||
            todayOnly.isBefore(bseDay3Only));
  }

  Future<void> _checkBSEStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && nextBSEDate != null) {
      try {
        // Calculate BSE recommended days (3 and 5 days after period for window)
        DateTime periodDate = nextBSEDate!.subtract(const Duration(days: 7));
        DateTime bseDay1 = periodDate.add(const Duration(days: 3));
        DateTime bseDay3 = periodDate.add(const Duration(days: 5));

        // Check if current date is past the BSE window
        DateTime today = DateTime.now();
        DateTime todayOnly = DateTime(today.year, today.month, today.day);
        DateTime bseDay3Only =
            DateTime(bseDay3.year, bseDay3.month, bseDay3.day);

        // Only check if we're within or past the BSE window
        if (todayOnly.isAfter(bseDay3Only)) {
          setState(() {
            _hasDoneBSEThisMonth = false;
          });
          return;
        }

        // Check Firestore for BSE records in BSE_Answers collection
        final bseCollection = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('BSE_Answers');

        // Get BSE answers within the recommended window (bseDay1 to bseDay3)
        DateTime bseDay1Start = DateTime(bseDay1.year, bseDay1.month, bseDay1.day);
        DateTime bseDay3End = DateTime(bseDay3.year, bseDay3.month, bseDay3.day, 23, 59, 59);

        final querySnapshot = await bseCollection
            .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(bseDay1Start))
            .where('timestamp', isLessThanOrEqualTo: Timestamp.fromDate(bseDay3End))
            .limit(1)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          setState(() {
            _hasDoneBSEThisMonth = true;
          });
          return;
        }

        setState(() {
          _hasDoneBSEThisMonth = false;
        });
      } catch (e) {
        debugPrint('Error checking BSE status: $e');
      }
    }
  }

  Future<void> _fetchUserData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          final data = userDoc.data() as Map<String, dynamic>?;
          setState(() {
            _userName = data?['userName'] ?? 'Guest';
            String gender = (data?['gender'] ?? 'UNKNOWN').toString().toUpperCase();

            // Set profile picture based on gender
            _profileImage = (gender == 'MALE' || gender == 'LELAKI')
                ? 'assets/icon/male.webp'
                : 'assets/icon/female.png';
          });
        }
      } catch (e) {
        // Error fetching user data
      }
    }
  }

  Future<void> _fetchNextBSEDate() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final docRef =
          FirebaseFirestore.instance.collection('users').doc(user.uid);
      DocumentSnapshot userDoc = await docRef.get();

      if (userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>? ?? {};
        final waktuHaid = data['Waktu_haid_terkini'];

        if (waktuHaid != null) {
          DateTime periodDate = DateTime.parse(waktuHaid);
          DateTime calculatedNextBSE = periodDate.add(const Duration(days: 7));
          setState(() {
            nextBSEDate = calculatedNextBSE;
          });
          // Check BSE status after fetching the date
          _checkBSEStatus();
        }
      }
    }
  }

  void _onNavItemSelected(int index) {
    if (index == 0) {
      if (isLandscape(context)) {
        setState(() {
          _selectedIndex = index;
          _landscapeRightContent = BukuPanduanPage(
            onItemSelected: _onNavItemSelected,
          );
        });
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => BukuPanduanPage(
              onItemSelected: _onNavItemSelected,
            ),
          ),
        );
      }
    } else if (index == 1) {
      if (isLandscape(context)) {
        setState(() {
          _selectedIndex = index;
          _landscapeRightContent = ReminderPage(
            onItemSelected: _onNavItemSelected,
          );
        });
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ReminderPage(
              onItemSelected: _onNavItemSelected,
            ),
          ),
        );
      }
    } else if (index == 2) {
      setState(() {
        _selectedIndex = index;
        _landscapeRightContent = null; // Reset to home content
      });
    } else if (index == 3) {
      if (isLandscape(context)) {
        setState(() {
          _selectedIndex = index;
          _landscapeRightContent = MyBSEPage(
            onNavItemSelected: _onNavItemSelected,
          );
        });
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MyBSEPage(
              onNavItemSelected: _onNavItemSelected,
            ),
          ),
        );
      }
    } else if (index == 4) {
      if (isLandscape(context)) {
        setState(() {
          _selectedIndex = index;
          _landscapeRightContent = AktivitiSelection(
            onNavItemSelected: _onNavItemSelected,
          );
        });
      } else {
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
  }

  String _getDayOfWeek() {
    List<String> daysEnglish = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    List<String> daysMalay = [
      'Isnin',
      'Selasa',
      'Rabu',
      'Khamis',
      'Jumaat',
      'Sabtu',
      'Ahad'
    ];
    bool isMalay = _userLanguage == 'Bahasa Melayu';
    return isMalay ? daysMalay[DateTime.now().weekday - 1] : daysEnglish[DateTime.now().weekday - 1];
  }

  String _getMonthAbbreviation(int month) {
    const monthsEnglish = [
      "JAN",
      "FEB",
      "MAR",
      "APR",
      "MAY",
      "JUN",
      "JUL",
      "AUG",
      "SEP",
      "OCT",
      "NOV",
      "DEC"
    ];
    const monthsMalay = [
      "JAN",
      "FEB",
      "MAC",
      "APR",
      "MEI",
      "JUN",
      "JUL",
      "OGO",
      "SEP",
      "OKT",
      "NOV",
      "DIS"
    ];
    bool isMalay = _userLanguage == 'Bahasa Melayu';
    return isMalay ? monthsMalay[month - 1] : monthsEnglish[month - 1];
  }

  List<DateTime> _getCurrentWeekDays() {
    DateTime now = DateTime.now();
    int currentWeekday = now.weekday; // 1 = Monday, 7 = Sunday
    DateTime monday = now.subtract(Duration(days: currentWeekday - 1));

    return List.generate(7, (index) => monday.add(Duration(days: index)));
  }

  bool _isPeriodDay(DateTime date) {
    // Check if this date matches the saved period date
    if (nextBSEDate == null) return false;

    // Calculate the period date from nextBSEDate (which is 7 days after period)
    DateTime periodDate = nextBSEDate!.subtract(const Duration(days: 7));

    return date.day == periodDate.day &&
        date.month == periodDate.month &&
        date.year == periodDate.year;
  }

  bool _isBSEDay(DateTime date) {
    // Check if this date is one of the BSE recommended days (3-5 days after period)
    if (nextBSEDate == null) return false;

    // Calculate BSE days (3, 4, 5 days after period)
    DateTime periodDate = nextBSEDate!.subtract(const Duration(days: 7));
    DateTime bseDay1 = periodDate.add(const Duration(days: 3));
    DateTime bseDay2 = periodDate.add(const Duration(days: 4));
    DateTime bseDay3 = periodDate.add(const Duration(days: 5));

    return (date.day == bseDay1.day &&
            date.month == bseDay1.month &&
            date.year == bseDay1.year) ||
        (date.day == bseDay2.day &&
            date.month == bseDay2.month &&
            date.year == bseDay2.year) ||
        (date.day == bseDay3.day &&
            date.month == bseDay3.month &&
            date.year == bseDay3.year);
  }

  Widget _buildLegendRow(Widget icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon on the left (takes fixed space)
        SizedBox(
          width: 50,
          child: Center(child: icon),
        ),
        const SizedBox(width: 15),
        // Text on the right (takes remaining space)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.sanchez(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: GoogleFonts.sanchez(
                  fontSize: 13,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEducationSection() {
    final tabs = [
      {
        'title': _userLanguage == 'Bahasa Melayu'
            ? 'Mitos'
            : 'Myths',
        'header': _userLanguage == 'Bahasa Melayu'
            ? 'MITOS KANSER PAYUDARA'
            : 'BREAST CANCER MYTHS',
        'caption': _userLanguage == 'Bahasa Melayu'
            ? 'Breastiku!, Jangan Terpedaya! Kenali Fakta Sebenar di Sebalik Mitos Kanser Payudara.\nLindungi diri anda dengan maklumat yang tepat dan elakkan kesalahfahaman yang boleh membahayakan kesihatan anda.'
            : 'Breastiku!, Don\'t Be Fooled! Know the Real Facts Behind Breast Cancer Myths.\nProtect yourself with accurate information and avoid misconceptions that can harm your health.',
        'type': 'carousel',
      },
      {
        'title': _userLanguage == 'Bahasa Melayu'
            ? 'Fakta'
            : 'Facts',
        'header': _userLanguage == 'Bahasa Melayu'
            ? 'FAKTA KANSER PAYUDARA'
            : 'BREAST CANCER FACTS',
        'caption': _userLanguage == 'Bahasa Melayu'
            ? 'Oktober adalah Bulan Kesedaran Kanser Payudara, dan orang ramai memakai merah jambu untuk menunjukkan sokongan mereka terhadap penyelidikan dan kesedaran kanser payudara.'
            : 'October is Breast Cancer Awareness Month, and people wear pink to show their support for breast cancer research and awareness.',
        'type': 'image',
      },
      {
        'title': _userLanguage == 'Bahasa Melayu'
            ? 'Risiko'
            : 'Risk',
        'header': _userLanguage == 'Bahasa Melayu'
            ? 'MENGURANGKAN RISIKO KANSER'
            : 'REDUCING CANCER RISK',
        'caption': _userLanguage == 'Bahasa Melayu'
            ? 'Apakah yang anda boleh lakukan untuk mengurangkan risiko kanser payudara?'
            : 'What can you do to reduce the risk of breast cancer?',
        'type': 'carousel2',
      },
    ];

    return Column(
      children: [
        // Myth or Facts Image on top
        Image.asset(
          _userLanguage == 'Bahasa Melayu'
              ? 'assets/homepage/mitos/mitos_dan_fakta.png'
              : 'assets/homepage/mitos/myth_or_facts.png',
          width: double.infinity,
          fit: BoxFit.cover,
        ),

        SizedBox(height: getResponsivePadding(context, 15)),

        // Main container
        Container(
          padding: EdgeInsets.all(getResponsivePadding(context, 5)),
          decoration: BoxDecoration(
            color: const Color(0xFF8B7375).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.all(getResponsivePadding(context, 15)),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: getResponsiveIcon(context, 20),
                      backgroundColor: Colors.white,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                            getResponsiveIcon(context, 20)),
                        child: Image.asset(
                          'assets/Logo/Cherit_noback.png',
                          width: getResponsiveIcon(context, 35),
                          height: getResponsiveIcon(context, 35),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: getResponsivePadding(context, 12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tabs[_educationTabIndex]['header'] as String,
                            style: GoogleFonts.sanchez(
                              fontSize: getResponsiveText(context, 14),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Universiti Kebangsaan Malaysia',
                            style: GoogleFonts.sanchez(
                              fontSize: getResponsiveText(context, 12),
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Tabs
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: getResponsivePadding(context, 15)),
                child: Row(
                  children: List.generate(tabs.length, (index) {
                    final isSelected = _educationTabIndex == index;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _educationTabIndex = index;
                          });
                        },
                        child: Container(
                          margin: EdgeInsets.only(
                            right: index < tabs.length - 1
                                ? getResponsivePadding(context, 8)
                                : 0,
                          ),
                          padding: EdgeInsets.symmetric(
                              vertical: getResponsivePadding(context, 12)),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            tabs[index]['title'] as String,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.sanchez(
                              fontSize: getResponsiveText(context, 14),
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? const Color(0xFF5D4A4F)
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              SizedBox(height: getResponsivePadding(context, 16)),

              // Content based on selected tab
              if (tabs[_educationTabIndex]['type'] == 'carousel')
                CarouselWidget(onCardTap: _onCarouselCardTap)
              else if (tabs[_educationTabIndex]['type'] == 'image')
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/mitos/merah1.png',
                      width: double.infinity,
                      height: 550,
                      fit: BoxFit.cover,
                    ),
                  ),
                )
              else if (tabs[_educationTabIndex]['type'] == 'carousel2')
                CarouselWidget1(onCardTap: _onCarouselCardTap),

              SizedBox(height: getResponsivePadding(context, 12)),

              // Like count
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: getResponsivePadding(context, 15)),
                child: Text(
                  '2,025 likes',
                  style: GoogleFonts.sanchez(
                    fontSize: getResponsiveText(context, 14),
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: getResponsivePadding(context, 8)),

              // Caption
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: getResponsivePadding(context, 15)),
                child: Text(
                  tabs[_educationTabIndex]['caption'] as String,
                  style: GoogleFonts.sanchez(
                    fontSize: getResponsiveText(context, 14),
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: getResponsivePadding(context, 15)),
            ],
          ),
        ),
      ],
    );
  }

  // Build left column for landscape mode (welcome container + calendar + buttons)
  Widget _buildLeftColumn(BuildContext context, double screenHeight) {
    final welcomeFontSize = screenHeight * 0.01;
    final usernameFontSize = screenHeight * 0.015;

    return Container(
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/background/school_background.jpg'),
          fit: BoxFit.cover,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(50),
          bottomRight: Radius.circular(50),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF8B5A3C).withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: const Color(0xFF8B5A3C).withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 30, left: 5, right: 5, bottom: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome message
                  Padding(
                    padding: const EdgeInsets.only(left: 25, right: 15),
                    child: Text(
                      _userLanguage == 'Bahasa Melayu'
                          ? 'Selamat Kembali,'
                          : 'Welcome Back,',
                      style: GoogleFonts.sanchez(
                        fontSize: welcomeFontSize,
                        fontWeight: FontWeight.normal,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            blurRadius: 5.0,
                            color: Colors.black.withValues(alpha: 0.3),
                            offset: const Offset(1, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Username
                  Padding(
                    padding: const EdgeInsets.only(left: 25, right: 15),
                    child: Text(
                      _userName.toUpperCase(),
                      style: GoogleFonts.sanchez(
                        fontSize: usernameFontSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            blurRadius: 5.0,
                            color: Colors.black.withValues(alpha: 0.3),
                            offset: const Offset(1, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Date container and calendar
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CalendarPage(),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(getResponsivePadding(context, 20)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                top: getResponsiveHeight(context, 10),
                                child: Text(
                                  '${_getMonthAbbreviation(DateTime.now().month)} ${DateTime.now().day.toString().padLeft(2, '0')}',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.sanchez(
                                    fontSize: getResponsiveText(context, 80),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              Text(
                                _getDayOfWeek(),
                                textAlign: TextAlign.center,
                                style: GoogleFonts.sanchez(
                                  fontSize: getResponsiveText(context, 20),
                                  fontWeight: FontWeight.w300,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.102),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Weekly calendar
                  _buildWeeklyCalendar(),
                  const SizedBox(height: 10),
                  // BSE button (conditional)
                  if (!_hasDoneBSEThisMonth && nextBSEDate != null && _isInBSEWindow()) ...[
                    const SizedBox(height: 20),
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          _navigateToPage(MyBSEPage(onNavItemSelected: _onNavItemSelected));
                        },
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.35,
                          padding: EdgeInsets.symmetric(vertical: getResponsivePadding(context, 15)),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.notifications_active,
                                color: Colors.white,
                                size: getResponsiveIcon(context, 24),
                              ),
                              SizedBox(width: getResponsivePadding(context, 10)),
                              Text(
                                _userLanguage == 'Bahasa Melayu'
                                    ? 'LAKUKAN BSE SEKARANG'
                                    : 'PERFORM BSE NOW',
                                style: GoogleFonts.sanchez(
                                  fontSize: getResponsiveText(context, 16),
                                  fontWeight: FontWeight.w300,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  // 4 Buttons Grid - 1x4 horizontal layout for left column
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        // Button 1 - Track Health
                        Expanded(
                          child: Container(
                            height: 65,
                            margin: const EdgeInsets.only(right: 5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                _userLanguage == 'Bahasa Melayu'
                                    ? 'assets/button_background/Health_BM.png'
                                    : 'assets/button_background/Health_BI.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        // Button 2 - Suggested Reading
                        Expanded(
                          child: Container(
                            height: 65,
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                _userLanguage == 'Bahasa Melayu'
                                    ? 'assets/button_background/Reading_BM.png'
                                    : 'assets/button_background/Reading_BI.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        // Button 3 - Reward
                        Expanded(
                          child: Container(
                            height: 65,
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                _userLanguage == 'Bahasa Melayu'
                                    ? 'assets/button_background/Reward_BM.png'
                                    : 'assets/button_background/Reward_BI.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        // Button 4 - Task
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _navigateToPage(const TaskPage());
                            },
                            child: Container(
                              height: 65,
                              margin: const EdgeInsets.only(left: 5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  _userLanguage == 'Bahasa Melayu'
                                      ? 'assets/button_background/Tasktracker_BM.png'
                                      : 'assets/button_background/tasktracker_BI.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Build right column for landscape mode (education section or navigated page)
  Widget _buildRightColumn(BuildContext context) {
    // If a page has been navigated to, show that page in the right panel
    if (_landscapeRightContent != null) {
      return Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background/nature_background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            // Back button bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Color(0xFF5D4A4F)),
                    onPressed: _showHomeContent,
                    tooltip: _userLanguage == 'Bahasa Melayu'
                        ? 'Kembali ke Laman Utama'
                        : 'Back to Home',
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _userLanguage == 'Bahasa Melayu'
                        ? 'Kembali ke Laman Utama'
                        : 'Back to Home',
                    style: GoogleFonts.sanchez(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF5D4A4F),
                    ),
                  ),
                ],
              ),
            ),
            // Page content
            Expanded(
              child: _landscapeRightContent!,
            ),
          ],
        ),
      );
    }

    // Otherwise, show the default home content (education section)
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/background/nature_background.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: getResponsivePadding(context, 8), vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Education Section with Tabs
              _buildEducationSection(),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyCalendar() {
    List<DateTime> weekDays = _getCurrentWeekDays();
    DateTime today = DateTime.now();

    // Weekday labels based on language
    final List<String> weekdayLabelsEnglish = [
      "Mon",
      "Tue",
      "Wed",
      "Thu",
      "Fri",
      "Sat",
      "Sun"
    ];

    final List<String> weekdayLabelsMalay = [
      "Isn",
      "Sel",
      "Rab",
      "Kha",
      "Jum",
      "Sab",
      "Ahd"
    ];

    bool isMalay = _userLanguage == 'Bahasa Melayu';
    final List<String> weekdayLabels = isMalay ? weekdayLabelsMalay : weekdayLabelsEnglish;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Calendar content - wrapped in Expanded to take remaining space
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Weekday labels
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: weekdayLabels.map((label) {
                    return Expanded(
                      child: Center(
                        child: Text(
                          label,
                          style: GoogleFonts.sanchez(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                // Date circles
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: weekDays.map((date) {
                    bool isToday = date.day == today.day &&
                        date.month == today.month &&
                        date.year == today.year;
                    bool isPeriod = _isPeriodDay(date);
                    bool isBSE = _isBSEDay(date);

                    return Expanded(
                      child: Center(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            double circleSize = constraints.maxWidth * 0.8;
                            circleSize = circleSize.clamp(30.0, 50.0);

                            // If it's a period day, show water droplet icon
                            if (isPeriod) {
                              return Icon(
                                Icons.water_drop,
                                color: Colors.red.shade800,
                                size: circleSize * 0.9,
                              );
                            }

                            // If it's a BSE day, show BSE icon
                            if (isBSE) {
                              return Image.asset(
                                'assets/icon/bseicon.png',
                                width: circleSize * 0.9,
                                height: circleSize * 0.9,
                                fit: BoxFit.contain,
                              );
                            }

                            // Otherwise show regular circle with date
                            return Container(
                              width: circleSize,
                              height: circleSize,
                              decoration: BoxDecoration(
                                color: isToday
                                    ? Colors.red.shade800
                                    : Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${date.day}',
                                  style: GoogleFonts.sanchez(
                                    fontSize: circleSize * 0.4,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        isToday ? Colors.white : Colors.black,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Information icon button on the right
          IconButton(
            icon: const Icon(
              Icons.info_outline,
              color: Colors.white,
              size: 28,
            ),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(
                    'Calendar Information',
                    style: GoogleFonts.sanchez(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'This shows the current week with important dates:',
                          style: GoogleFonts.sanchez(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Period day
                        _buildLegendRow(
                          Icon(
                            Icons.water_drop,
                            color: Colors.red.shade800,
                            size: 40,
                          ),
                          'Period Day',
                          'Indicates your menstrual period day',
                        ),
                        const SizedBox(height: 15),
                        // BSE day
                        _buildLegendRow(
                          Image.asset(
                            'assets/icon/bseicon.png',
                            width: 40,
                            height: 40,
                            fit: BoxFit.contain,
                          ),
                          'BSE Days',
                          'Recommended breast self-examination days (3-5 days after period)',
                        ),
                        const SizedBox(height: 15),
                        // Today
                        _buildLegendRow(
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.red.shade800,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '5',
                                style: GoogleFonts.sanchez(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          'Today',
                          'Current date highlighted in red',
                        ),
                        const SizedBox(height: 15),
                        // Regular day
                        _buildLegendRow(
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.grey, width: 1),
                            ),
                            child: Center(
                              child: Text(
                                '1',
                                style: GoogleFonts.sanchez(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          'Regular Day',
                          'Other days of the week',
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'OK',
                        style: GoogleFonts.sanchez(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Build skeleton loading placeholder for homepage
  Widget _buildHomeSkeleton() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Welcome section skeleton
          ShimmerEffect(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(40),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonLine(width: 120, height: 14),
                  const SizedBox(height: 8),
                  const SkeletonLine(width: 180, height: 20),
                  const SizedBox(height: 20),
                  // Date container skeleton
                  Container(
                    width: double.infinity,
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SkeletonLine(width: 80, height: 24),
                          SizedBox(height: 8),
                          SkeletonLine(width: 150, height: 60),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  // Weekly calendar skeleton
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(7, (index) => const SkeletonCircle(size: 40)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Button grid skeleton
          ShimmerEffect(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: List.generate(
                  4,
                  (index) => Expanded(
                    child: Container(
                      height: 100,
                      margin: EdgeInsets.only(right: index < 3 ? 8 : 0),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Education section skeleton
          ShimmerEffect(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  // Header skeleton
                  Row(
                    children: [
                      const SkeletonCircle(size: 40),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          SkeletonLine(width: 150, height: 14),
                          SizedBox(height: 4),
                          SkeletonLine(width: 200, height: 12),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Tabs skeleton
                  Row(
                    children: List.generate(
                      3,
                      (index) => Expanded(
                        child: Container(
                          height: 40,
                          margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Carousel skeleton
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFE7EEFF), // Light blue background to match image
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu,
              color: Colors.black, size: getResponsiveIcon(context, 30)),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MenuPage(),
              ),
            ).then((_) {
              // Refresh language when returning from menu
              if (_userLanguage != globals.appLanguage) {
                setState(() {
                  _userLanguage = globals.appLanguage;
                });
              }
            });
          },
        ),
        centerTitle: true,
        title: Image.asset(
          'assets/Logo/Cherit_noback.png',
          height: getResponsiveHeight(context, 40),
          fit: BoxFit.contain,
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: getResponsivePadding(context, 8)),
            child: Row(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _userLanguage == 'Bahasa Melayu'
                          ? 'Tahap 1'
                          : 'Level 1',
                      style: GoogleFonts.sanchez(
                        fontSize: getResponsiveText(context, 14),
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: getResponsivePadding(context, 4)),
                    Row(
                      children: [
                        Container(
                          width: getResponsiveHeight(context, 60),
                          height: getResponsiveHeight(context, 6),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: 0.0, // 0/10 progress
                              backgroundColor: Colors.transparent,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF4CAF50), // Green progress bar
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: getResponsivePadding(context, 4)),
                        Text(
                          '0/10 XP',
                          style: GoogleFonts.sanchez(
                            fontSize: getResponsiveText(context, 10),
                            fontWeight: FontWeight.w600,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(width: getResponsivePadding(context, 8)),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfilePage(),
                      ),
                    ).then((_) {
                      // Refresh language when returning from profile page
                      if (_userLanguage != globals.appLanguage) {
                        setState(() {
                          _userLanguage = globals.appLanguage;
                        });
                      }
                    });
                  },
                  child: CircleAvatar(
                    radius: getResponsiveIcon(context, 20),
                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(getResponsiveIcon(context, 20)),
                      child: Image.asset(
                        _profileImage,
                        width: getResponsiveIcon(context, 35),
                        height: getResponsiveIcon(context, 35),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _isLoading
          ? _buildHomeSkeleton()
          : isLandscape(context)
              ? Row(
                  children: [
                    // Left column (40% width) - Welcome, Calendar, Buttons
                    Expanded(
                      flex: 4,
                      child: SingleChildScrollView(
                        child: _buildLeftColumn(context, MediaQuery.of(context).size.height),
                      ),
                    ),
                    // Right column (60% width) - Education section, Banner
                    Expanded(
                      flex: 6,
                      child: _buildRightColumn(context),
                    ),
                  ],
                )
              : SingleChildScrollView(
              child: Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/background/nature_background.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  children: [
              // Single unified container with matching background color
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  image: const DecorationImage(
                    image:
                        AssetImage('assets/background/school_background.jpg'),
                    fit: BoxFit.cover,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(50),
                    bottomRight: Radius.circular(50),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(
                        10), // Increased padding for better spacing
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Calculate responsive sizes based on screen dimensions
                        final screenHeight = MediaQuery.of(context).size.height;
                        final welcomeFontSize = getResponsiveText(context, 08);
                        final usernameFontSize = getResponsiveText(context, 12);

                        return Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF8B5A3C).withValues(
                                alpha:
                                    0.6), // Semi-transparent overlay for readability
                            borderRadius: BorderRadius.circular(
                                40), // Matched to outer container minus padding
                            border: Border.all(
                              color: const Color(0xFF8B5A3C)
                                  .withValues(alpha: 0.3),
                              width: 2,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(
                                top: 30, left: 5, right: 5, bottom: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment
                                  .start, // Changed to left alignment
                              children: [
                                // Welcome message
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 25, right: 15),
                                  child: Text(
                                    _userLanguage == 'Bahasa Melayu'
                                        ? 'Selamat Kembali,'
                                        : 'Welcome Back,',
                                    style: GoogleFonts.sanchez(
                                      fontSize: welcomeFontSize,
                                      fontWeight: FontWeight
                                          .normal, // Changed from w600 to normal (thin)
                                      color: Colors.white,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 5.0,
                                          color: Colors.black
                                              .withValues(alpha: 0.3),
                                          offset: const Offset(1, 1),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                // Username
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 25, right: 15),
                                  child: Text(
                                    _userName.toUpperCase(),
                                    style: GoogleFonts.sanchez(
                                      fontSize: usernameFontSize,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 5.0,
                                          color: Colors.black
                                              .withValues(alpha: 0.3),
                                          offset: const Offset(1, 1),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                // White container below username - clickable to navigate to calendar
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const CalendarPage(),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(
                                        getResponsivePadding(context, 20)),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Stack(
                                          clipBehavior: Clip.none,
                                          alignment: Alignment.center,
                                          children: [
                                            // Date (positioned behind)
                                            Positioned(
                                              top: getResponsiveHeight(
                                                  context, 10),
                                              child: Text(
                                                '${_getMonthAbbreviation(DateTime.now().month)} ${DateTime.now().day.toString().padLeft(2, '0')}',
                                                textAlign: TextAlign.center,
                                                style: GoogleFonts.sanchez(
                                                  fontSize: getResponsiveText(
                                                      context, 80),
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ),
                                            // Day of week (Monday) - overlapping on top
                                            Text(
                                              _getDayOfWeek(),
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.sanchez(
                                                fontSize: getResponsiveText(
                                                    context, 20),
                                                fontWeight: FontWeight.w300,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: screenHeight * 0.102),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 15),
                                // Weekly Calendar inside brown container
                                _buildWeeklyCalendar(),

                                // BSE Button - show only if not done in any of the 3 days
                                if (!_hasDoneBSEThisMonth &&
                                    nextBSEDate != null &&
                                    _isInBSEWindow()) ...[
                                  const SizedBox(height: 20),
                                  Center(
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => MyBSEPage(
                                                onNavItemSelected:
                                                    _onNavItemSelected),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.75,
                                        padding: EdgeInsets.symmetric(
                                            vertical: getResponsivePadding(
                                                context, 15)),
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.5),
                                          borderRadius:
                                              BorderRadius.circular(30),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.2),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.notifications_active,
                                              color: Colors.white,
                                              size: getResponsiveIcon(
                                                  context, 24),
                                            ),
                                            SizedBox(
                                                width: getResponsivePadding(
                                                    context, 10)),
                                            Text(
                                              _userLanguage == 'Bahasa Melayu'
                                                  ? 'LAKUKAN BSE SEKARANG'
                                                  : 'PERFORM BSE NOW',
                                              style: GoogleFonts.sanchez(
                                                fontSize: getResponsiveText(
                                                    context, 16),
                                                fontWeight: FontWeight.w300,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              // Rest of content
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // 1x4 Horizontal Grid Buttons
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: getResponsivePadding(context, 12)),
                      child: Row(
                        children: [
                          // Button 1 - Track Health
                          Expanded(
                            child: Container(
                              height: getResponsiveHeight(context, 120),
                              margin: EdgeInsets.only(
                                  right: getResponsivePadding(context, 8)),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.asset(
                                  _userLanguage == 'Bahasa Melayu'
                                      ? 'assets/button_background/Health_BM.png'
                                      : 'assets/button_background/Health_BI.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          // Button 2 - Suggested Reading
                          Expanded(
                            child: Container(
                              height: getResponsiveHeight(context, 120),
                              margin: EdgeInsets.only(
                                  right: getResponsivePadding(context, 8)),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.asset(
                                  _userLanguage == 'Bahasa Melayu'
                                      ? 'assets/button_background/Reading_BM.png'
                                      : 'assets/button_background/Reading_BI.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          // Button 3 - Reward
                          Expanded(
                            child: Container(
                              height: getResponsiveHeight(context, 120),
                              margin: EdgeInsets.only(
                                  right: getResponsivePadding(context, 8)),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.asset(
                                  _userLanguage == 'Bahasa Melayu'
                                      ? 'assets/button_background/Reward_BM.png'
                                      : 'assets/button_background/Reward_BI.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          // Button 4 - Task
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const TaskPage(),
                                  ),
                                );
                              },
                              child: Container(
                                height: getResponsiveHeight(context, 120),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.1),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.asset(
                                    _userLanguage == 'Bahasa Melayu'
                                        ? 'assets/button_background/Tasktracker_BM.png'
                                        : 'assets/button_background/tasktracker_BI.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Education Section with Tabs
                    _buildEducationSection(),

                    const SizedBox(height: 50),
                  ],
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
