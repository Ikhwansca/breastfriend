import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:breastfriend/Registration/getstarted2.dart';
import 'package:breastfriend/Registration/registration_progress_bar.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:breastfriend/utils/responsive_utils.dart';

class QuestionsPage extends StatefulWidget {
  const QuestionsPage({Key? key}) : super(key: key);

  @override
  State<QuestionsPage> createState() => _QuestionsPageState();
}

class _QuestionsPageState extends State<QuestionsPage> {
  late String greetingText;
  late String nameQuestionText;
  late String continueButtonText;

  // Controller to store the name input
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _updateLanguageStrings();
  }

  void _updateLanguageStrings() {
    final appLanguage = globals.appLanguage;
    if (appLanguage == 'Bahasa Melayu') {
      greetingText =
          'Hai, kawan!\nSebelum kita menjadi sahabat baik, kami perlu bertanya beberapa soalan untuk memberi anda pengalaman yang terbaik.';
      nameQuestionText = 'Masukkan nama anda:';
      continueButtonText = 'TERUSKAN';
    } else {
      greetingText =
          'Hello, friend!\nBefore we become best friends, we need to ask you a few questions to give you the best experience.';
      nameQuestionText = 'Enter your name:';
      continueButtonText = 'CONTINUE';
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;

    // Bigger logo that scales with screen size
    final logoSize = (screenWidth * 0.5).clamp(150.0, 280.0);
    final horizontalPadding = ResponsiveUtils.getResponsivePadding(context, 24);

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
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button and Progress Bar Row
                  Padding(
                    padding: EdgeInsets.only(
                      top: ResponsiveUtils.getResponsivePadding(context, 16),
                    ),
                    child: Row(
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
                          child: RegistrationProgressBar(currentStep: 1),
                        ),
                        // Spacer to balance the back button
                        SizedBox(width: ResponsiveUtils.getResponsiveIcon(context, 40)),
                      ],
                    ),
                  ),

                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, isSmallScreen ? 16 : 24)),

                  // Logo - centered
                  Center(
                    child: Image.asset(
                      'assets/Logo/Cherit_noback.png',
                      height: logoSize,
                      width: logoSize,
                      fit: BoxFit.contain,
                    ),
                  ),

                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, isSmallScreen ? 16 : 24)),

                  // Greeting and Description Text
                  Center(
                    child: Text(
                      greetingText,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                        fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ),

                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 30)),

                  // Username Input Container
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.black, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nameQuestionText,
                          style: GoogleFonts.roboto(
                            fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            hintText: 'Enter your name',
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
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
                        final name = _nameController.text.trim();

                        if (name.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GenderPage(userName: name),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter your name'),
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
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  // Spacer to push Find Us On to bottom
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),

                  // Find Us On Section - Smaller and at bottom
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          globals.appLanguage == 'Bahasa Melayu'
                              ? 'Ikut Kami Di'
                              : 'Find Us On',
                          style: GoogleFonts.roboto(
                            fontSize: ResponsiveUtils.getResponsiveText(context, 11),
                            fontWeight: FontWeight.w500,
                            color: Colors.black54,
                          ),
                        ),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 6)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildSocialIcon(
                              FontAwesomeIcons.facebook,
                              const Color(0xFF1877F2),
                              'https://facebook.com',
                            ),
                            SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 10)),
                            _buildSocialIcon(
                              FontAwesomeIcons.xTwitter,
                              Colors.black,
                              'https://twitter.com',
                            ),
                            SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 10)),
                            _buildSocialIcon(
                              FontAwesomeIcons.tiktok,
                              Colors.black,
                              'https://tiktok.com',
                            ),
                            SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 10)),
                            _buildSocialIcon(
                              FontAwesomeIcons.instagram,
                              const Color(0xFFE4405F),
                              'https://instagram.com',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon, Color color, String url) {
    return GestureDetector(
      onTap: () => _launchUrl(url),
      child: Container(
        width: ResponsiveUtils.getResponsiveIcon(context, 32),
        height: ResponsiveUtils.getResponsiveIcon(context, 32),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: FaIcon(
            icon,
            color: color,
            size: ResponsiveUtils.getResponsiveIcon(context, 16),
          ),
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
