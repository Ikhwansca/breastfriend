import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/HomePage/bottomnavigationbar.dart';
import 'package:breastfriend/aktiviti/matchmemorystartpage.dart';
import 'package:breastfriend/aktiviti/ujianfaktapayudara.dart';
import 'package:breastfriend/aktiviti/myth_smasher_start_page.dart';
import 'package:breastfriend/HomePage/homepage.dart';
import 'package:breastfriend/Guidebook/bukupanduanpage.dart';
import 'package:breastfriend/Reminder/reminderpage.dart';
import 'package:breastfriend/BSE/bsepage.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:breastfriend/utils/responsive_utils.dart';

class AktivitiSelection extends StatefulWidget {
  final ValueChanged<int> onNavItemSelected;

  const AktivitiSelection({
    Key? key,
    required this.onNavItemSelected,
  }) : super(key: key);

  @override
  _AktivitiSelectionState createState() => _AktivitiSelectionState();
}

class _AktivitiSelectionState extends State<AktivitiSelection> {
  int _selectedIndex = 4;

  void _onNavItemSelected(int index) {
    if (index == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BukuPanduanPage(
            onItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ReminderPage(
            onItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomePage(),
        ),
      );
    } else if (index == 3) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MyBSEPage(
            onNavItemSelected: _onNavItemSelected,
          ),
        ),
      );
    } else if (index == 4) {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  Widget _buildGameCard({
    required String imagePath,
    required VoidCallback onTap,
    required double cardHeight,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: cardHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.getResponsiveBorderRadius(context, 12),
          ),
          image: DecorationImage(
            image: AssetImage(imagePath),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildMythSmasherCard(double cardHeight) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MythSmasherStartPage()),
        );
      },
      child: Container(
        width: double.infinity,
        height: cardHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.getResponsiveBorderRadius(context, 12),
          ),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1a1a2e),
              Color(0xFF16213e),
              Color(0xFF0f3460),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withAlpha(51),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Stack(
          children: [
            // Bubble decorations
            Positioned(
              right: 20,
              top: 10,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.withAlpha(77),
                ),
              ),
            ),
            Positioned(
              right: 50,
              bottom: 15,
              child: Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.withAlpha(51),
                ),
              ),
            ),
            // Text content
            Padding(
              padding: EdgeInsets.all(
                ResponsiveUtils.getResponsivePadding(context, 16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'MYTH SMASHER',
                    style: GoogleFonts.sanchez(
                      fontSize: ResponsiveUtils.getResponsiveText(context, 20),
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    globals.appLanguage == 'Bahasa Melayu'
                        ? 'Pecahkan Mitos Kanser Payudara!'
                        : 'Smash Breast Cancer Myths!',
                    style: GoogleFonts.sanchez(
                      fontSize: ResponsiveUtils.getResponsiveText(context, 12),
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingButton(double buttonHeight) {
    return SizedBox(
      width: double.infinity,
      height: buttonHeight,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.getResponsiveBorderRadius(context, 8),
            ),
          ),
          elevation: 2,
        ),
        child: Text(
          globals.appLanguage == 'Bahasa Melayu'
              ? 'PERMAINAN AKAN DATANG'
              : 'UPCOMING GAMES',
          style: GoogleFonts.sanchez(
            fontSize: ResponsiveUtils.getResponsiveText(context, 14),
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF5D4A4F);
    const textColor = Colors.white;

    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;
    final isSmallScreen = screenHeight < 700;

    // Calculate card height based on screen size
    double cardHeight;
    if (isSmallScreen) {
      cardHeight = screenHeight * 0.12;
    } else if (isTablet) {
      cardHeight = screenHeight * 0.12;
    } else {
      cardHeight = screenHeight * 0.15;
    }
    cardHeight = cardHeight.clamp(80.0, 150.0);

    final buttonHeight = ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 48);
    final spacing = ResponsiveUtils.getResponsiveSpacing(context, isSmallScreen ? 12 : 16);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          globals.appLanguage == 'Bahasa Melayu' ? 'Aktiviti' : 'Activity',
          style: GoogleFonts.sanchez(
            fontWeight: FontWeight.bold,
            color: textColor,
            fontSize: ResponsiveUtils.getResponsiveText(context, 20),
          ),
        ),
        backgroundColor: backgroundColor,
        elevation: 0,
      ),
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 600 : double.infinity,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.getResponsivePadding(context, 24),
                vertical: ResponsiveUtils.getResponsivePadding(context, isSmallScreen ? 16 : 32),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    globals.appLanguage == 'Bahasa Melayu'
                        ? 'Uji diri anda dengan bermain permainan dan kuiz!'
                        : 'Test yourself by playing games and quizzes!',
                    style: GoogleFonts.sanchez(
                      fontSize: ResponsiveUtils.getResponsiveText(context, 18),
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, isSmallScreen ? 24 : 40)),

                  // Quiz Game Card
                  _buildGameCard(
                    imagePath: 'assets/aktivitibanner/2.png',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => UjianFaktaSelectionPage()),
                      );
                    },
                    cardHeight: cardHeight,
                  ),

                  SizedBox(height: spacing),

                  // Memory Game Card
                  _buildGameCard(
                    imagePath: 'assets/aktivitibanner/1.png',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MatchingMemoryStartPage()),
                      );
                    },
                    cardHeight: cardHeight,
                  ),

                  SizedBox(height: spacing),

                  // Myth Smasher Game Card
                  _buildMythSmasherCard(cardHeight),

                  SizedBox(height: spacing),

                  // Upcoming Games Buttons
                  _buildUpcomingButton(buttonHeight),
                  SizedBox(height: spacing),
                  _buildUpcomingButton(buttonHeight),
                ],
              ),
            ),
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
