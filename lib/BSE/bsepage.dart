import 'package:flutter/material.dart';
import 'package:breastfriend/HomePage/bottomnavigationbar.dart';
import 'package:breastfriend/BSE/BSEexampage.dart';
import 'package:breastfriend/BSE/panduanBSE.dart';
import 'package:breastfriend/BSE/imagecarrousel.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:breastfriend/HomePage/homepage.dart';
import 'package:breastfriend/Guidebook/bukupanduanpage.dart';
import 'package:breastfriend/Reminder/reminderpage.dart';
import 'package:breastfriend/aktiviti/aktivitiselection.dart';
import 'package:breastfriend/utils/responsive_utils.dart';

class MyBSEPage extends StatefulWidget {
  final ValueChanged<int> onNavItemSelected;

  const MyBSEPage({
    Key? key,
    required this.onNavItemSelected,
  }) : super(key: key);

  @override
  _MyBSEPageState createState() => _MyBSEPageState();
}

class _MyBSEPageState extends State<MyBSEPage> {
  int _selectedIndex = 3;

  void _showImageCard(BuildContext context, String imagePath) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () => Navigator.of(dialogContext).pop(),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  color: const Color(0x80000000),
                ),
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.getResponsiveBorderRadius(dialogContext, 16),
                    ),
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                      width: MediaQuery.of(dialogContext).size.width * 0.9,
                      height: MediaQuery.of(dialogContext).size.height * 0.7,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: MediaQuery.of(dialogContext).size.width * 0.9,
                          height: MediaQuery.of(dialogContext).size.height * 0.7,
                          color: Colors.grey[300],
                          child: Center(
                            child: Icon(
                              Icons.broken_image,
                              size: ResponsiveUtils.getResponsiveIcon(dialogContext, 50),
                              color: Colors.grey,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  bottom: MediaQuery.of(dialogContext).size.height * 0.1,
                  child: GestureDetector(
                    onTap: () => Navigator.of(dialogContext).pop(),
                    child: Container(
                      width: ResponsiveUtils.getResponsiveIcon(dialogContext, 40),
                      height: ResponsiveUtils.getResponsiveIcon(dialogContext, 40),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey,
                      ),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: ResponsiveUtils.getResponsiveIcon(dialogContext, 24),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showImageCarousel(
    BuildContext context,
    List<String> images, {
    bool showCalendarButton = false,
    VoidCallback? onCalendarButtonPressed,
    Color backgroundColor = const Color(0xFF910D51),
    String buttonLabel = 'Go to Reminder',
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return ImageCarouselDialog(
          images: images,
          showCalendarButton: showCalendarButton,
          onCalendarButtonPressed: onCalendarButtonPressed,
          backgroundColor: backgroundColor,
          buttonLabel: buttonLabel,
        );
      },
    );
  }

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
      setState(() {
        _selectedIndex = index;
      });
    } else if (index == 4) {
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

  Widget _buildSectionCard({
    required double sectionHeight,
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: ResponsiveUtils.getResponsivePadding(context, 8),
        horizontal: ResponsiveUtils.getResponsivePadding(context, 16),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.getResponsiveBorderRadius(context, 20),
          ),
          child: Container(
            height: sectionHeight,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(imagePath),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;
    final isSmallScreen = screenHeight < 700;

    // Calculate section height based on screen size
    double sectionHeight;
    if (isSmallScreen) {
      sectionHeight = screenHeight * 0.18;
    } else if (isTablet) {
      sectionHeight = screenHeight * 0.15;
    } else {
      sectionHeight = screenHeight * 0.2;
    }
    sectionHeight = sectionHeight.clamp(100.0, 200.0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF5D4A4F),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
            size: ResponsiveUtils.getResponsiveIcon(context, 24),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 700 : double.infinity,
            ),
            child: Column(
              children: [
                // Section 1
                _buildSectionCard(
                  sectionHeight: sectionHeight,
                  imagePath: globals.appLanguage == 'Bahasa Melayu'
                      ? 'assets/MYBSE_ENGLISH_MALAY/1.png'
                      : 'assets/MYBSE_ENGLISH_MALAY/6.png',
                  onTap: () {
                    _showImageCard(context, 'assets/card/1.png');
                  },
                ),

                // Section 2
                _buildSectionCard(
                  sectionHeight: sectionHeight,
                  imagePath: globals.appLanguage == 'Bahasa Melayu'
                      ? 'assets/MYBSE_ENGLISH_MALAY/2.png'
                      : 'assets/MYBSE_ENGLISH_MALAY/7.png',
                  onTap: () {
                    _showImageCarousel(
                      context,
                      [
                        'assets/pentingkah/1.png',
                        'assets/pentingkah/2.png',
                        'assets/pentingkah/3.png',
                        'assets/pentingkah/4.png',
                        'assets/pentingkah/5.png',
                      ],
                      showCalendarButton: true,
                      onCalendarButtonPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const PanduanBSEPage()),
                        );
                      },
                      buttonLabel: 'Panduan Pemeriksaan Kendiri Payudara',
                    );
                  },
                ),

                // Section 3
                _buildSectionCard(
                  sectionHeight: sectionHeight,
                  imagePath: globals.appLanguage == 'Bahasa Melayu'
                      ? 'assets/MYBSE_ENGLISH_MALAY/3.png'
                      : 'assets/MYBSE_ENGLISH_MALAY/8.png',
                  onTap: () {
                    _showImageCarousel(
                      context,
                      [
                        'assets/bilakah/1.png',
                        'assets/bilakah/2.png',
                        'assets/bilakah/3.png',
                        'assets/bilakah/4.png',
                        'assets/bilakah/5.png',
                      ],
                      backgroundColor: const Color(0xFF788a98),
                      showCalendarButton: true,
                      onCalendarButtonPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const PanduanBSEPage()),
                        );
                      },
                      buttonLabel: 'Selesai dan ke Panduan BSE',
                    );
                  },
                ),

                // Section 4
                _buildSectionCard(
                  sectionHeight: sectionHeight,
                  imagePath: globals.appLanguage == 'Bahasa Melayu'
                      ? 'assets/MYBSE_ENGLISH_MALAY/4.png'
                      : 'assets/MYBSE_ENGLISH_MALAY/9.png',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PanduanBSEPage()),
                    );
                  },
                ),

                // Section 5
                _buildSectionCard(
                  sectionHeight: sectionHeight,
                  imagePath: globals.appLanguage == 'Bahasa Melayu'
                      ? 'assets/MYBSE_ENGLISH_MALAY/5.png'
                      : 'assets/MYBSE_ENGLISH_MALAY/10.png',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => BSEPage()),
                    );
                  },
                ),

                SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),
              ],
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
