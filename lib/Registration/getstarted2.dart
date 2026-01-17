import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:breastfriend/Registration/getstarted3.dart';
import 'package:breastfriend/Registration/registration_progress_bar.dart';
import 'package:breastfriend/utils/responsive_utils.dart';

class GenderPage extends StatefulWidget {
  final String userName; // Received name parameter
  const GenderPage({Key? key, required this.userName}) : super(key: key);

  @override
  State<GenderPage> createState() => _GenderPageState();
}

class _GenderPageState extends State<GenderPage> {
  late String genderTitleText;
  late String maleText;
  late String femaleText;
  late String preferNotToAnswerText;
  late String continueButtonText;

  String selectedGender = '';
  late String welcomeMessage;// Tracks the selected gender

  @override
  void initState() {
    super.initState();
    _updateLanguageStrings();
  }

  // Update text dynamically based on language
  void _updateLanguageStrings() {
    if (globals.appLanguage == 'Bahasa Melayu') {
      genderTitleText = 'Pilih jantina anda:';
      maleText = 'LELAKI';
      femaleText = 'PEREMPUAN';
      preferNotToAnswerText = 'Tidak Ingin Menjawab';
      continueButtonText = 'TERUSKAN';
      welcomeMessage = 'Selamat datang, ${widget.userName}!';
    } else {
      genderTitleText = 'Select your gender:';
      maleText = 'MALE';
      femaleText = 'FEMALE';
      preferNotToAnswerText = 'Prefer not to answer';
      continueButtonText = 'CONTINUE';
      welcomeMessage = 'Welcome, ${widget.userName}!';
    }
  }

  bool get _isPreferNotToAnswer =>
      selectedGender == 'Prefer not to answer' ||
      selectedGender == 'Tidak Ingin Menjawab';

  @override
  Widget build(BuildContext context) {
    // Determine avatar and welcome message based on selected gender
    String avatarAsset = selectedGender == 'LELAKI' || selectedGender == 'MALE'
        ? 'assets/icon/male.webp'
        : selectedGender == 'PEREMPUAN' || selectedGender == 'FEMALE'
        ? 'assets/icon/female.png'
        : 'assets/images/default_avatar.png';

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background/nature_background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.getResponsivePadding(context, 24),
                vertical: ResponsiveUtils.getResponsivePadding(context, 16),
              ),
              child: Column(
                children: [
                  // Back button and Progress Bar Row
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: ResponsiveUtils.getResponsiveIcon(context, 40),
                          height: ResponsiveUtils.getResponsiveIcon(context, 40),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(26),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.arrow_back,
                            color: const Color(0xFFD04868),
                            size: ResponsiveUtils.getResponsiveIcon(context, 24),
                          ),
                        ),
                      ),
                      const Expanded(
                        child: RegistrationProgressBar(currentStep: 2),
                      ),
                      SizedBox(width: ResponsiveUtils.getResponsiveIcon(context, 40)),
                    ],
                  ),

                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),

                  // Avatar and Welcome Message
                  if (_isPreferNotToAnswer)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: ResponsiveUtils.getResponsiveIcon(context, 55),
                          backgroundImage: const AssetImage('assets/icon/female.png'),
                          backgroundColor: Colors.white,
                        ),
                        SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 16)),
                        CircleAvatar(
                          radius: ResponsiveUtils.getResponsiveIcon(context, 55),
                          backgroundImage: const AssetImage('assets/icon/male.webp'),
                          backgroundColor: Colors.white,
                        ),
                      ],
                    )
                  else
                    CircleAvatar(
                      radius: ResponsiveUtils.getResponsiveIcon(context, 80),
                      backgroundImage: AssetImage(avatarAsset),
                      backgroundColor: Colors.white,
                    ),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 10)),
                  Text(
                    welcomeMessage,
                    style: GoogleFonts.roboto(
                      fontSize: ResponsiveUtils.getResponsiveText(context, 22),
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),

                  // White Background Container
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(ResponsiveUtils.getResponsivePadding(context, 20)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          genderTitleText,
                          style: GoogleFonts.roboto(
                            fontSize: ResponsiveUtils.getResponsiveText(context, 20),
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _genderButton(maleText),
                            _genderButton(femaleText),
                          ],
                        ),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),
                        // -or- divider
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 1,
                                color: Colors.black38,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                globals.appLanguage == 'Bahasa Melayu' ? '-atau-' : '-or-',
                                style: GoogleFonts.roboto(
                                  fontSize: ResponsiveUtils.getResponsiveText(context, 12),
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 1,
                                color: Colors.black38,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),
                        // Prefer not to answer button
                        _preferNotToAnswerButton(),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),
                      ],
                    ),
                  ),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 30)),

                  // Continue Button
                  SizedBox(
                    width: double.infinity,
                    height: ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 50),
                    child: ElevatedButton(
                      onPressed: () {
                        if (selectedGender.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BirthdayPage(
                                userName: widget.userName,
                                gender: selectedGender,
                              ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select a gender'),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD04868),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        continueButtonText,
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getResponsiveText(context, 16),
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
      ),
    );
  }

  // Gender Button Widget
  Widget _genderButton(String gender) {
    bool isSelected = selectedGender == gender;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedGender = gender;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: isTablet ? 18 : 15,
          horizontal: isTablet ? 40 : 30,
        ),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black87 : Colors.transparent,
          border: Border.all(color: Colors.black87, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          gender,
          style: TextStyle(
            fontSize: ResponsiveUtils.getResponsiveText(context, isTablet ? 18 : 16),
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  // Prefer not to answer Button Widget
  Widget _preferNotToAnswerButton() {
    bool isSelected = _isPreferNotToAnswer;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedGender = preferNotToAnswerText;
        });
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          vertical: isTablet ? 16 : 12,
          horizontal: isTablet ? 24 : 16,
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD04868) : Colors.transparent,
          border: Border.all(
            color: isSelected ? const Color(0xFFD04868) : Colors.black54,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          preferNotToAnswerText,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: ResponsiveUtils.getResponsiveText(context, isTablet ? 16 : 14),
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black54,
          ),
        ),
      ),
    );
  }
}
