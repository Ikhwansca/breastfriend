import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/HomePage/carrouselslider.dart';
import 'package:breastfriend/widget/cardlipping.dart';
import 'package:breastfriend/HomePage/bottomnavigationbar.dart';
import 'package:breastfriend/HomePage/weeklycalendar.dart';
import 'package:breastfriend/Reminder/reminderpage.dart';
import 'package:breastfriend/Guidebook/bukupanduanpage.dart';
import 'package:breastfriend/aktiviti/aktivitiselection.dart';
import 'package:breastfriend/BSE/bsepage.dart';
import 'package:breastfriend/Profilepicture/profilepicture.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:ui'; // Import for BackdropFilter
import 'package:breastfriend/Reminder/editcalendarpopup.dart';
import 'package:breastfriend/BSE/panduanBSE.dart';
import 'package:breastfriend/Reminder/kalendar.dart';
import 'package:breastfriend/HomePage/app_drawer.dart';
import 'package:breastfriend/HomePage/carrouselslider1.dart';
import 'package:breastfriend/BSE/BSEexampage.dart';
//remove in production
import 'package:breastfriend/Test/movingbackground.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _showFlippingCard = false; // Controls visibility of the flipping card
  double _bottomPosition = -300; // Initial position for sliding animation
  String _frontImage = "assets/homepage/mitos/1.png"; // Default front image
  String _backImage = "assets/homepage/mitos/2.png"; // Default back image
  int _selectedIndex = 2; // Default to Home page
  String _profileImage = 'assets/Logo/Cherit_noback.png';
  bool isSwitched = false;  // <--- Add this line
  bool _isHidden = false;

  // Key to trigger flipping animation
  GlobalKey<FlippingCardState> flippingCardKey = GlobalKey();
  //Calendar design and appbar
  bool _isCalendarInFocus = true; // Track calendar focus state
  final ScrollController _scrollController = ScrollController();

  String _userName = 'Guest';



  @override
  void initState() {
    super.initState();
    _fetchUserGender();
    _scrollController.addListener(_onScroll);
  }

  void _updateReminderStatus(bool value) {
    // For example, you might want to store the reminder status in Firestore:
    print('Reminder status updated to: $value');


  User? user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    FirebaseFirestore.instance.collection('users').doc(user.uid).update({
      'Reminder': value,
    }).then((_) {
      print('Reminder updated in Firestore.');
    }).catchError((error) {
      print('Failed to update reminder in Firestore: $error');
    });
  }
  }
  void _showOptionsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.black87,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text(
            'Options',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Do you want to hide this post?',
            style: TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _isHidden = true;
                });
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Hide',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                setState;
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingButton() {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          "Loading...",
          style: GoogleFonts.sanchez(
            fontSize: 16,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
  Widget _buildNAButton() {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/icon/bseicon.png', width: 40, height: 40),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "PEMERIKSAAN KENDIRI",
                style: GoogleFonts.sanchez(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "N/A",
                style: GoogleFonts.sanchez(
                  fontSize: 14,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildUpdateButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        EditCalendarPopup.showPopup(context, (DateTime selectedDate) {
          _updateWaktuHaidTerkini(selectedDate);
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey[400],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/icon/bseicon.png', width: 40, height: 40),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "PEMERIKSAAN KENDIRI",
                style: GoogleFonts.sanchez(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "KEMASKINI",
                style: GoogleFonts.sanchez(
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  void _showEarlyExamDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Pemeriksaan Awal", style: GoogleFonts.sanchez(fontSize: 20, fontWeight: FontWeight.bold)),
        content: Text(
          "Anda ingin melakukan PEMERIKSAAN KENDIRI lebih awal daripada tarikh yang disyorkan. Teruskan?",
          style: GoogleFonts.sanchez(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Batal", style: GoogleFonts.sanchez(fontSize: 16, color: Colors.red)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => BSEPage()));
            },
            child: Text("Teruskan", style: GoogleFonts.sanchez(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }










  void _onScroll() {
    double calendarPosition = 200.0; // Approximate Y-position where the calendar is located
    if (_scrollController.offset > calendarPosition && _isCalendarInFocus) {
      setState(() {
        _isCalendarInFocus = false;
      });
    } else if (_scrollController.offset <= calendarPosition && !_isCalendarInFocus) {
      setState(() {
        _isCalendarInFocus = true;
      });
    }
  }
  Future<void> _fetchUserGender() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          setState(() {
            _userName = userDoc['userName'] ?? 'Guest';  // Fetch user's name
            String gender = userDoc['gender'] ?? 'UNKNOWN';

            // Set profile picture based on gender
            _profileImage = (gender.toUpperCase() == 'MALE' || gender.toUpperCase() == 'LELAKI')
                ? 'assets/icon/male.webp'
                : 'assets/icon/female.png';
          });
        }
      } catch (e) {
        print('Error fetching user data: $e');
      }
    } else {
      setState(() {
        _userName = 'Guest';
        _profileImage = 'assets/Logo/Cherit_noback.png'; // Default image if not logged in
      });
    }
  }
  // Handle carousel card tap
  void _onCarouselCardTap(String frontImage, String backImage) {
    setState(() {
      _frontImage = frontImage;
      _backImage = backImage;
      _showFlippingCard = true;

      // Slide the card into position
      _bottomPosition = MediaQuery.of(context).size.height / 2 - 100;

      // Automatically trigger flip after 3 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _flipCard();
        }
      });
    });
  }
  Future<void> _updateWaktuHaidTerkini(DateTime newDate) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(
        {'Waktu_haid_terkini': newDate.toIso8601String()},
        SetOptions(merge: true),
      );
      // Optionally call setState() or re-run your FutureBuilder if you want to update the UI immediately
      setState(() {});
    }
  }

  // Close the flipping card and reset its position
  void _closeFlippingCard() {
    setState(() {
      _showFlippingCard = false;
      _bottomPosition = -300; // Move card off-screen
    });
  }

  // Handle navigation bar item selection
  void _onNavItemSelected(int index) {
    if (index == 1) { // Navigate to Reminder Page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ReminderPage(
            onItemSelected: _onNavItemSelected,
          ),
        ),
      );
    }
    else if (index == 0) { // Navigate to Buku Panduan Page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BukuPanduanPage(
            onItemSelected: _onNavItemSelected, // Pass the callback
          ),
        ),
      );
    }else if (index == 2) { // Navigate to Buku Panduan Page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HomePage(// Pass the callback
          ),
        ),
      );
    }
    else if (index == 4) {
      // Navigate to AktivitiSelection Page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AktivitiSelection(
            // Use the same callback that you use for ReminderPage
            onNavItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else if (index == 3) {
      // Navigate to MyBSEPage
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MyBSEPage(
            // Use the same callback
            onNavItemSelected: _onNavItemSelected,
          ),
        ),
      );
    }

    else {
      setState(() {
        _selectedIndex = index; // Update selected index for other tabs
      });
    }
  }


  String _getMonthAbbreviation(int month) {
    const months = [
      "JAN", "FEB", "MAC", "APR", "MEI", "JUN",
      "JUL", "OGOS", "SEP", "OKT", "NOV", "DISEMBER"
    ];
    return months[month - 1];
  }
  String _getFormattedTodayDate() {
    DateTime now = DateTime.now();
    return "${now.day}/${now.month}/${now.year}";
  }
  String _getFormattedLongDate() {
    DateTime now = DateTime.now();
    List<String> months = [
      "January", "February", "March", "April", "May", "June",
      "July", "August", "September", "October", "November", "December"
    ];
    return "${now.day} ${months[now.month - 1]} ${now.year}";
  }

  void _toggleCalendarFocus(bool isInFocus) {
    setState(() {
      _isCalendarInFocus = isInFocus;
    });
  }




  // Trigger the flip animation
  void _flipCard() {
    flippingCardKey.currentState?.flipCard();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      // AppBar with Profile Icon and Menu Button
      appBar: AppBar(
        backgroundColor: _isCalendarInFocus ? Colors.transparent : const Color(0xFF5D4A4F),
        elevation: 0,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: Icon(Icons.menu, color: _isCalendarInFocus ? Colors.black : Colors.white),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        title: _isCalendarInFocus
            ? Image.asset(
          'assets/Logo/Cherit_noback.png',
          width: 120,
          height: 120,
          fit: BoxFit.contain,
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.calendar_today, color: Colors.white, size: 24),
                const SizedBox(width: 10),
                Text(
                  'Today:',
                  style: GoogleFonts.sanchez(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              _getFormattedLongDate(),
              style: GoogleFonts.sanchez(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: _profileImage.isNotEmpty && _profileImage != 'assets/Logo/Cherit.png'
                ? Image.asset(
              _profileImage,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
            )
                : Icon(
              Icons.account_circle,
              color: _isCalendarInFocus ? Colors.black : Colors.white,
              size: 40,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfilePage (),
                ),
              );
            },
          ),
        ],
      ),





      // Drawer Navigation (Hamburger Menu)
      drawer:  AppDrawer(),
      body: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: MovingBackground(scrollController: _scrollController),
          ),
          // Background with gradient
          /*
          GestureDetector(
            onTap: () => _toggleCalendarFocus(false), // Lose focus when tapping outside
            child: Container(
              width: double.infinity,
              height: double.infinity,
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
            ),
          ),
          */
          // Main content wrapped in a scrollable view
          SingleChildScrollView(
            controller: _scrollController, // Attach scroll controller here
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () =>  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => CalendarPage()), // Navigate to CalendarPage
    ),// Focus on calendar
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20), // Adjusted margin for spacing
                    padding: const EdgeInsets.all(10), // Added padding for inner content
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.7), // Slightly more opaque background
                      borderRadius: BorderRadius.circular(20), // Increased border radius
                      border: Border.all(
                        color: Colors.black,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          spreadRadius: 3,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    width: MediaQuery.of(context).size.width * 0.5, // Adjusted width for better fit
                    height: MediaQuery.of(context).size.width * 0.5, // Adjusted height

                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Background Image with Blur Effect
                          Positioned.fill(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0), // Stronger blur effect
                              child: Container(
                                color: Colors.white.withOpacity(0.4), // More prominent white tint
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: Image.asset(
                              'assets/Logo/Cherit_noback.png', // Make sure the path is correct
                              fit: BoxFit.cover, // Cover the entire container
                              color: Colors.white.withOpacity(0.4), // Add transparency
                               // Blend for a smooth effect
                            ),
                          ),
                          // Calendar Content
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                FittedBox(
                                  child: Text(
                                    "${DateTime.now().day}",
                                    style: GoogleFonts.sanchez(
                                      fontSize: MediaQuery.of(context).size.width * 0.15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                FittedBox(
                                  child: Text(
                                    _getMonthAbbreviation(DateTime.now().month),
                                    style: GoogleFonts.sanchez(
                                      fontSize: MediaQuery.of(context).size.width * 0.05,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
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
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),  // Horizontal padding
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,  // Keep row content compact
                      crossAxisAlignment: CrossAxisAlignment.center,  // Align items vertically centered
                      children: [
                        // Profile Picture
                        CircleAvatar(
                          radius: 40, // Adjust size as needed
                          backgroundImage: _profileImage.isNotEmpty && _profileImage != 'assets/Logo/Cherit_noback.png'
                              ? AssetImage(_profileImage)
                              : const AssetImage('assets/Logo/Cherit_noback.png'), // Fallback image
                          backgroundColor: Colors.grey[300],
                        ),
                        const SizedBox(width: 15), // Spacing between profile picture and text

                        // Text Section
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,  // Align text to the left
                          children: [
                            Text(
                              "Selamat kembali,Breastiku!",
                              style: GoogleFonts.sanchez(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 5), // Spacing between lines
                            Text(
                              _userName,
                              style: GoogleFonts.sanchez(
                                fontSize: 15, // Slightly larger for emphasis
                                fontWeight: FontWeight.bold,
                                color: Colors.pinkAccent,
                              ),
                              softWrap: true, // ✅ Allows text to wrap
                              overflow: TextOverflow.visible, // ✅ Ensures overflow goes to next line
                              maxLines: 2, // ✅ Allows unlimited lines for wrapping
                            ),

                          ],
                        ),
                      ],
                    ),
                  ),
                ),



                const SizedBox(height: 20),

                SizedBox(
                  width: screenWidth * 0.8,
                  child: FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance
                        .collection('users')
                        .doc(FirebaseAuth.instance.currentUser?.uid)
                        .get(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return _buildLoadingButton();
                      }

                      if (!snapshot.hasData || !snapshot.data!.exists) {
                        return _buildNAButton();
                      }

                      var userData = snapshot.data!.data() as Map<String, dynamic>;
                      String? haidDateStr = userData['Waktu_haid_terkini'];

                      if (haidDateStr == null) {
                        return _buildUpdateButton(context);
                      }

                      DateTime haidDate = DateTime.parse(haidDateStr);
                      DateTime todayDateOnly = DateTime.now();
                      DateTime periodStartDate = DateTime(haidDate.year, haidDate.month, haidDate.day);
                      DateTime checkupStartDate = periodStartDate.add(const Duration(days: 3));
                      DateTime checkupEndDate = periodStartDate.add(const Duration(days: 5));

                      // 🔹 Check if today is within the recommended BSE days
                      bool isExaminationDay = todayDateOnly.isAfter(checkupStartDate.subtract(const Duration(days: 1))) &&
                          todayDateOnly.isBefore(checkupEndDate.add(const Duration(days: 1)));

                      int daysUntilCheckup = checkupStartDate.difference(todayDateOnly).inDays;

                      return FutureBuilder<QuerySnapshot>(
                        future: FirebaseFirestore.instance
                            .collection('users')
                            .doc(FirebaseAuth.instance.currentUser?.uid)
                            .collection('BSE_Answers')
                            .where('timestamp', isGreaterThanOrEqualTo: DateTime(todayDateOnly.year, todayDateOnly.month, todayDateOnly.day))
                            .where('timestamp', isLessThan: DateTime(todayDateOnly.year, todayDateOnly.month, todayDateOnly.day + 1))
                            .get(),
                        builder: (context, historySnapshot) {
                          bool hasPerformedBSE = historySnapshot.hasData && historySnapshot.data!.docs.isNotEmpty;
                          Color buttonColor;
                          String buttonText;

                          if (hasPerformedBSE) {
                            buttonColor = Colors.greenAccent;
                            buttonText = "Tahniah! Anda telah melakukan \nBSE hari ini";
                          } else if (isExaminationDay) {
                            buttonColor = Colors.pinkAccent;
                            buttonText = "HARI INI!";
                          } else if (daysUntilCheckup > 0) {
                            buttonColor = Colors.white;
                            buttonText = "$daysUntilCheckup HARI";
                          } else {
                            buttonColor = Colors.grey[400]!;
                            buttonText = "KEMASKINI";
                          }

                          return ElevatedButton(
                            onPressed: () {
                              if (hasPerformedBSE) {
                                return; // No action if already done
                              } else if (isExaminationDay) {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => BSEPage()));
                              } else if (daysUntilCheckup > 0) {
                                _showEarlyExamDialog(context);
                              } else {
                                EditCalendarPopup.showPopup(context, (DateTime selectedDate) {
                                  _updateWaktuHaidTerkini(selectedDate);
                                });
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: buttonColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset('assets/icon/bseicon.png', width: 40, height: 40),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "PEMERIKSAAN KENDIRI",
                                      style: GoogleFonts.sanchez(
                                        fontSize: 16,
                                        color: hasPerformedBSE ? Colors.black : Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      buttonText,
                                      style: GoogleFonts.sanchez(
                                        fontSize: 14,
                                        color: hasPerformedBSE ? Colors.black : Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),


                const SizedBox(height: 40),



                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4), // Padding on both sides of the screen
                  child: Container(
                    decoration: BoxDecoration(
                      // Background color with opacity
                      borderRadius: BorderRadius.circular(20), // Rounded corners
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5), // Padding inside the container
                    alignment: Alignment.center, // Center-align content
                    child: Image.asset(
                      'assets/banner/1.png', // Replace with your actual image path
                      fit: BoxFit.fill, // Ensures the image fits within the container
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5), // Padding on both sides of the screen
                  child: StatefulBuilder(
                    builder: (context, setState) {


                      return Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF5D4A4F).withOpacity(0.9), // Background color with opacity
                          borderRadius: BorderRadius.circular(20), // Rounded corners
                        ),
                        padding: const EdgeInsets.all(8), // Padding inside the container
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Profile section (User image and username)
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(50), // Circular profile image
                                  child: Image.asset(
                                    'assets/Logo/Cherit.png', // Replace with actual profile image path
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 20), // Spacing between image and text
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'MITOS KANSER PAYUDARA', // Replace with dynamic title
                                      style: GoogleFonts.sanchez(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      'Universiti Kebangsaan Malaysia', // Replace with dynamic title
                                      style: GoogleFonts.sanchez(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.more_vert, color: Colors.white), // Options menu icon
                                  onPressed: _showOptionsDialog,
                                ),
                              ],
                            ),
                            if (!_isHidden) ...[
                              const SizedBox(height: 16), // Spacing before carousel

                              // Custom CarouselWidget Implementation
                              CarouselWidget(
                                onCardTap: _onCarouselCardTap,
                              ),

                              const SizedBox(height: 8), // Spacing after carousel

                              // Post actions (Like, Comment, Share)
                              Row(
                                children: [
                                  const Icon(Icons.favorite_border, color: Colors.white, size: 28),
                                  const SizedBox(width: 12),
                                  const Icon(Icons.comment_outlined, color: Colors.white, size: 28),
                                  const SizedBox(width: 12),
                                  const Icon(Icons.send_outlined, color: Colors.white, size: 28),
                                  const Spacer(),
                                  const Icon(Icons.bookmark_border, color: Colors.white, size: 28),
                                ],
                              ),
                              const SizedBox(height: 8), // Spacing before caption

                              // Like count
                              Text(
                                '2,025 likes', // Example like count
                                style: GoogleFonts.sanchez(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),

                              // Caption
                              Text(
                                'Breastiku!, Jangan Terpedaya! Kenali Fakta Sebenar di Sebalik Mitos Kanser Payudara.',
                                style: GoogleFonts.sanchez(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Lindungi diri anda dengan maklumat yang tepat dan elakkan kesalahfahaman yang boleh membahayakan kesihatan anda.',
                                style: GoogleFonts.sanchez(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),


                const SizedBox(height: 40),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5), // Padding on both sides of the screen
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF5D4A4F).withOpacity(0.7), // Background color with opacity
                      borderRadius: BorderRadius.circular(20), // Rounded corners
                    ),
                    padding: const EdgeInsets.all(8), // Padding inside the container
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile section (User image and username)
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(50), // Circular profile image
                              child: Image.asset(
                                'assets/Logo/Cherit.png', // Replace with actual profile image path
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 20), // Spacing between image and text
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'FAKTA KANSER PAYUDARA', // Replace with dynamic title
                                  style: GoogleFonts.sanchez(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  'Universiti Kebangsaan Malaysia', // Replace with dynamic date
                                  style: GoogleFonts.sanchez(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.more_vert, color: Colors.white), // Options menu icon
                              onPressed: _showOptionsDialog,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16), // Spacing before image

                        // Single Image Implementation
                        ClipRRect(
                          borderRadius: BorderRadius.circular(15), // Rounded corners for the image
                          child: Image.asset(
                            'assets/mitos/merah1.png', // Replace with the actual image path
                            width: double.infinity, // Full width of the container
                            height: 550, // Fixed height for the image
                            fit: BoxFit.cover, // Ensure the image covers the available space
                          ),
                        ),

                        const SizedBox(height: 8), // Spacing after image

                        // Post actions (Like, Comment, Share)
                        Row(
                          children: [
                            const Icon(Icons.favorite_border, color: Colors.white, size: 28),
                            const SizedBox(width: 12),
                            const Icon(Icons.comment_outlined, color: Colors.white, size: 28),
                            const SizedBox(width: 12),
                            const Icon(Icons.send_outlined, color: Colors.white, size: 28),
                            const Spacer(),
                            const Icon(Icons.bookmark_border, color: Colors.white, size: 28),
                          ],
                        ),
                        const SizedBox(height: 8), // Spacing before caption

                        // Like count
                        Text(
                          '2,025 likes', // Example like count
                          style: GoogleFonts.sanchez(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Caption
                        Text(
                          'Oktober adalah Bulan Kesedaran Kanser Payudara, dan orang ramai memakai merah jambu untuk menunjukkan sokongan mereka terhadap penyelidikan dan kesedaran kanser payudara.',
                          style: GoogleFonts.sanchez(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5), // Padding on both sides of the screen
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF5D4A4F).withOpacity(0.7), // Background color with opacity
                      borderRadius: BorderRadius.circular(20), // Rounded corners
                    ),
                    padding: const EdgeInsets.all(8), // Padding inside the container
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile section (User image and username)
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(50), // Circular profile image
                              child: Image.asset(
                                'assets/Logo/Cherit.png', // Replace with actual profile image path
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 20), // Spacing between image and text
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MENGURANGKAN RISIKO KANSER',// Replace with dynamic title
                                  style: GoogleFonts.sanchez(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,

                                  ),
                                ),
                                Text(
                                  'Universiti Kebangsaan Malaysia', // Replace with dynamic title
                                  style: GoogleFonts.sanchez(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            Spacer(),
                            Icon(Icons.more_vert, color: Colors.white), // Options menu icon
                          ],
                        ),
                        const SizedBox(height: 16), // Spacing before carousel

                        // Custom CarouselWidget Implementation
                        CarouselWidget1(
                          onCardTap: _onCarouselCardTap,
                        ),

                        const SizedBox(height: 8), // Spacing after carousel

                        // Post actions (Like, Comment, Share)
                        Row(
                          children: [
                            Icon(Icons.favorite_border, color: Colors.white, size: 28),
                            const SizedBox(width: 12),
                            Icon(Icons.comment_outlined, color: Colors.white, size: 28),
                            const SizedBox(width: 12),
                            Icon(Icons.send_outlined, color: Colors.white, size: 28),
                            Spacer(),
                            Icon(Icons.bookmark_border, color: Colors.white, size: 28),
                          ],
                        ),
                        const SizedBox(height: 8), // Spacing before caption

                        // Like count
                        Text(
                          '2,025 likes', // Example like count
                          style: GoogleFonts.sanchez(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Caption
                        Text(
                          ' Apakah yang anda boleh lakukan untuk mengurangkan risiko kanser payudara?',
                          style: GoogleFonts.sanchez(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 4),

                        // View comments
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),




/*
                // Carousel Widget
                SizedBox(
                  height: 300,
                  child: CarouselWidget(
                    onCardTap: _onCarouselCardTap,
                  ),
                ),

                */

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4), // Padding on both sides of the screen
                  child: Container(
                    decoration: BoxDecoration(
                      // Background color with opacity
                      borderRadius: BorderRadius.circular(20), // Rounded corners
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5), // Padding inside the container
                    alignment: Alignment.center, // Center-align content
                    child: Image.asset(
                      'assets/banner/2.png', // Replace with your actual image path
                      fit: BoxFit.fill, // Ensures the image fits within the container
                    ),
                  ),
                ),
                /* Enable this to allow toggle state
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
                                // Here is the Row containing both the Switch and the "Ya" or "Tidak" text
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
                */
                const SizedBox(height: 20),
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
                      height: 180,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        // Use your asset as the background image
                        image: const DecorationImage(
                          image: AssetImage('assets/homepage/BSE4.png'),
                          fit: BoxFit.cover, // or BoxFit.fill, BoxFit.contain, etc.
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => CalendarPage()),
                      );
                    },
                    child: Container(
                      // Set a fixed height if you prefer, e.g. height: 120,
                      height: 180,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        // Use your asset as the background image
                        image: const DecorationImage(
                          image: AssetImage('assets/homepage/BSE3.png'),
                          fit: BoxFit.cover, // or BoxFit.fill, BoxFit.contain, etc.
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 50),

              ],
            ),
          ),

          if (_showFlippingCard)
            GestureDetector(
              onTap: _closeFlippingCard,
              behavior: HitTestBehavior.opaque,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    color: Colors.black.withOpacity(0.6),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: FlippingCard(
                      key: flippingCardKey,
                      frontImagePath: _frontImage,
                      backImagePaths: [
                        'assets/homepage/mitos/2.png',
                        'assets/homepage/mitos/3.png',
                        'assets/homepage/mitos/4.png',
                      ],
                      onClose: _closeFlippingCard,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onItemSelected: _onNavItemSelected,
      ),
    );
  }
}