import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:breastfriend/Registration/login.dart';
import 'package:breastfriend/Registration/getstarted1.dart';
import 'package:breastfriend/HomePage/homepage.dart';
import 'package:breastfriend/utils/responsive_utils.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final List<String> languages = ['Bahasa Melayu', 'English'];
  String selectedLanguage = globals.appLanguage;
  late String selectLanguageText;
  late String registerButtonText;
  late String loginButtonText = 'LOGIN';

  @override
  void initState() {
    super.initState();
    _loadLanguagePreference().then((_) {
      _checkLoggedInUser();
    });
  }

  Future<void> _loadLanguagePreference() async {
    String? savedLanguage = await _secureStorage.read(key: 'language');
    if (!mounted) return;
    setState(() {
      selectedLanguage = savedLanguage ?? 'Bahasa Melayu';
      globals.appLanguage = selectedLanguage;
      _updateLanguageStrings();
    });
  }

  Future<void> _checkLoggedInUser() async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot userDoc = await _firestore.collection('users').doc(user.uid).get();
        if (!mounted) return;

        if (userDoc.exists && userDoc.data() != null) {
          String? userName = userDoc['userName'];

          if (userName != null && userName.isNotEmpty) {
            setState(() {
              loginButtonText = selectedLanguage == 'Bahasa Melayu'
                  ? 'Log masuk $userName'
                  : 'Log in as $userName';
            });
          } else {
            setState(() {
              loginButtonText = selectedLanguage == 'Bahasa Melayu'
                  ? 'Log masuk Pengguna'
                  : 'Log in as User';
            });
          }
        } else {
          setState(() {
            loginButtonText = selectedLanguage == 'Bahasa Melayu' ? 'LOG MASUK' : 'LOGIN';
          });
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          loginButtonText = selectedLanguage == 'Bahasa Melayu' ? 'LOG MASUK' : 'LOGIN';
        });
      }
    } else {
      _updateLanguageStrings();
    }
  }

  Future<void> _saveLanguagePreference(String language) async {
    await _secureStorage.write(key: 'language', value: language);
    if (!mounted) return;
    setState(() {
      selectedLanguage = language;
      globals.appLanguage = language;
      _updateLanguageStrings();
    });
  }

  void _updateLanguageStrings() {
    if (selectedLanguage == 'Bahasa Melayu') {
      selectLanguageText = 'Sila Pilih Bahasa';
      registerButtonText = 'DAFTAR';
      if (!loginButtonText.contains('Log masuk') && !loginButtonText.contains('Log in as')) {
        loginButtonText = 'LOG MASUK';
      } else if (loginButtonText.contains('Log in as')) {
        loginButtonText = loginButtonText.replaceFirst('Log in as', 'Log masuk');
      }
    } else {
      selectLanguageText = 'Select Language';
      registerButtonText = 'REGISTER';
      if (!loginButtonText.contains('Log masuk') && !loginButtonText.contains('Log in as')) {
        loginButtonText = 'LOGIN';
      } else if (loginButtonText.contains('Log masuk')) {
        loginButtonText = loginButtonText.replaceFirst('Log masuk', 'Log in as');
      }
    }
  }

  void _handleLoginButtonPress() {
    User? user = _auth.currentUser;
    if (user != null && (loginButtonText.contains('Log in as') || loginButtonText.contains('Log masuk'))) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } else {
      _showLoginSlider();
    }
  }

  void _showLoginSlider() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return LoginSlider(
          onLogin: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HomePage()),
            );
          },
        );
      },
    );
  }

  void _handleGuestLogin() {
    _showGuestEmailDialog();
  }

  void _showGuestEmailDialog() {
    final TextEditingController emailController = TextEditingController();
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: Text(
                          selectedLanguage == 'Bahasa Melayu'
                              ? 'Log Masuk Sebagai Tetamu'
                              : 'Guest Login',
                          style: GoogleFonts.sanchez(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          selectedLanguage == 'Bahasa Melayu'
                              ? 'Sila masukkan alamat e-mel anda supaya kami boleh menjejaki kemajuan anda.'
                              : 'Please enter your email address so we can track your progress.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.sanchez(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: selectedLanguage == 'Bahasa Melayu' ? 'E-mel' : 'Email',
                          labelStyle: GoogleFonts.sanchez(fontSize: 16),
                          hintText: selectedLanguage == 'Bahasa Melayu'
                              ? 'contoh@email.com'
                              : 'example@email.com',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFD04868), width: 2),
                          ),
                          prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFFD04868)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                        style: GoogleFonts.sanchez(fontSize: 16),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () async {
                                  final email = emailController.text.trim();

                                  // Validate email
                                  if (email.isEmpty) {
                                    _showGuestEmailError(
                                      context,
                                      selectedLanguage == 'Bahasa Melayu'
                                          ? 'Sila masukkan alamat e-mel.'
                                          : 'Please enter an email address.',
                                    );
                                    return;
                                  }

                                  // Basic email format validation
                                  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                                  if (!emailRegex.hasMatch(email)) {
                                    _showGuestEmailError(
                                      context,
                                      selectedLanguage == 'Bahasa Melayu'
                                          ? 'Format e-mel tidak sah.'
                                          : 'Invalid email format.',
                                    );
                                    return;
                                  }

                                  setModalState(() {
                                    isLoading = true;
                                  });

                                  // Capture navigator and scaffold messenger before async gap
                                  final navigator = Navigator.of(context);
                                  final scaffoldMessenger = ScaffoldMessenger.of(context);
                                  final errorMessage = selectedLanguage == 'Bahasa Melayu'
                                      ? 'Ralat berlaku. Sila cuba lagi.'
                                      : 'An error occurred. Please try again.';

                                  try {
                                    // Check if email exists in Firestore users collection
                                    final querySnapshot = await _firestore
                                        .collection('users')
                                        .where('email', isEqualTo: email)
                                        .limit(1)
                                        .get();

                                    if (!mounted) return;

                                    if (querySnapshot.docs.isNotEmpty) {
                                      // Email is registered - prompt to login
                                      setModalState(() {
                                        isLoading = false;
                                      });
                                      navigator.pop();
                                      _showRegisteredEmailDialog(email);
                                    } else {
                                      // Email not registered - allow guest access
                                      // Store guest email for tracking (using secure storage)
                                      await _secureStorage.write(key: 'guest_email', value: email);

                                      navigator.pop();
                                      if (!mounted) return;
                                      navigator.pushReplacement(
                                        MaterialPageRoute(builder: (_) => const HomePage()),
                                      );
                                    }
                                  } catch (e) {
                                    if (!mounted) return;
                                    setModalState(() {
                                      isLoading = false;
                                    });
                                    scaffoldMessenger.showSnackBar(
                                      SnackBar(
                                        content: Text(errorMessage, style: GoogleFonts.sanchez()),
                                        backgroundColor: Colors.redAccent,
                                        behavior: SnackBarBehavior.floating,
                                        margin: const EdgeInsets.all(16),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                          child: isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : Text(
                                  selectedLanguage == 'Bahasa Melayu' ? 'TERUSKAN' : 'CONTINUE',
                                  style: GoogleFonts.sanchez(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showGuestEmailError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.sanchez()),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showRegisteredEmailDialog(String email) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: Color(0xFFD04868)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                selectedLanguage == 'Bahasa Melayu'
                    ? 'E-mel Telah Didaftarkan'
                    : 'Email Already Registered',
                style: GoogleFonts.sanchez(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              selectedLanguage == 'Bahasa Melayu'
                  ? 'Alamat e-mel "$email" telah didaftarkan. Sila log masuk menggunakan akaun anda.'
                  : 'The email address "$email" is already registered. Please login using your account.',
              style: GoogleFonts.sanchez(fontSize: 14, color: Colors.grey[700]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              selectedLanguage == 'Bahasa Melayu' ? 'Batal' : 'Cancel',
              style: GoogleFonts.sanchez(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showLoginSlider();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD04868),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              selectedLanguage == 'Bahasa Melayu' ? 'Log Masuk' : 'Login',
              style: GoogleFonts.sanchez(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutUs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          selectedLanguage == 'Bahasa Melayu' ? 'Tentang Kami' : 'About Us',
          style: GoogleFonts.sanchez(fontWeight: FontWeight.bold),
        ),
        content: Text(
          selectedLanguage == 'Bahasa Melayu'
              ? 'BreastFriend ialah aplikasi kesedaran kanser payu dara yang membantu wanita memahami dan memantau kesihatan payu dara mereka.'
              : 'BreastFriend is a breast cancer awareness app that helps women understand and monitor their breast health.',
          style: GoogleFonts.sanchez(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(selectedLanguage == 'Bahasa Melayu' ? 'Tutup' : 'Close'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyNotice() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          selectedLanguage == 'Bahasa Melayu' ? 'Notis Privasi' : 'Privacy Notice',
          style: GoogleFonts.sanchez(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Text(
            selectedLanguage == 'Bahasa Melayu'
                ? 'Kami menghormati privasi anda. Data peribadi anda disimpan dengan selamat dan tidak akan dikongsikan kepada pihak ketiga tanpa keizinan anda.'
                : 'We respect your privacy. Your personal data is stored securely and will not be shared with third parties without your consent.',
            style: GoogleFonts.sanchez(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(selectedLanguage == 'Bahasa Melayu' ? 'Tutup' : 'Close'),
          ),
        ],
      ),
    );
  }

  void _showVersionInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          selectedLanguage == 'Bahasa Melayu' ? 'Maklumat Versi' : 'Version Information',
          style: GoogleFonts.sanchez(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('BreastFriend', style: GoogleFonts.sanchez(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Version: 1.0.0', style: GoogleFonts.sanchez()),
            Text('Build: 1', style: GoogleFonts.sanchez()),
            const SizedBox(height: 8),
            Text('© 2024 BreastFriend', style: GoogleFonts.sanchez(color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(selectedLanguage == 'Bahasa Melayu' ? 'Tutup' : 'Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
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

  Widget _buildBookmarkTab({
    required String label,
    required VoidCallback onTap,
    required double topPosition,
    required Color color,
  }) {
    return Positioned(
      right: 0,
      top: topPosition,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              bottomLeft: Radius.circular(8),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(40),
                blurRadius: 4,
                offset: const Offset(-2, 2),
              ),
            ],
          ),
          child: RotatedBox(
            quarterTurns: 3,
            child: Text(
              label,
              style: GoogleFonts.sanchez(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _updateLanguageStrings();

    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 700;
    final isTablet = screenWidth >= 600;

    // Calculate logo size based on screen
    double logoSize = isSmallScreen
        ? screenWidth * 0.5
        : isTablet
            ? screenWidth * 0.35
            : screenWidth * 0.6;
    logoSize = logoSize.clamp(150.0, 350.0);

    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/background/nature_background.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Main Content
          SafeArea(
              child: Column(
                children: [
                  // Language Dropdown at Top
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.getResponsivePadding(context, 24),
                      vertical: ResponsiveUtils.getResponsivePadding(context, 12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(230),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(20),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedLanguage,
                              icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFD04868)),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  _saveLanguagePreference(newValue);
                                }
                              },
                              items: languages.map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: Image.asset(
                                      value == 'Bahasa Melayu'
                                          ? 'assets/background/language_BM.png'
                                          : 'assets/background/language_BI.png',
                                      height: 30,
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: value == 'Bahasa Melayu'
                                                ? Colors.red.shade700
                                                : Colors.blue.shade700,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            value == 'Bahasa Melayu' ? 'BM' : 'EN',
                                            style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Scrollable Content
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveUtils.getResponsivePadding(context, 24),
                          vertical: ResponsiveUtils.getResponsivePadding(context, 16),
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isTablet ? 500 : double.infinity,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Logo
                              Image.asset(
                                'assets/Logo/Cherit_noback.png',
                                height: logoSize,
                                width: logoSize,
                                fit: BoxFit.contain,
                              ),
                              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, isSmallScreen ? 16 : 24)),

                              // Register Button
                        SizedBox(
                          width: double.infinity,
                          height: ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 48),
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const QuestionsPage()),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD04868),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                                ),
                              ),
                            ),
                            child: Text(
                              registerButtonText,
                              style: GoogleFonts.sanchez(
                                fontSize: ResponsiveUtils.getResponsiveText(context, 14),
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 12)),

                        // Login Button
                        SizedBox(
                          width: double.infinity,
                          height: ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 48),
                          child: ElevatedButton(
                            onPressed: _handleLoginButtonPress,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: loginButtonText.contains('Log masuk') || loginButtonText.contains('Log in as')
                                  ? Colors.green
                                  : Colors.grey[500],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                                ),
                              ),
                            ),
                            child: Text(
                              loginButtonText,
                              style: GoogleFonts.sanchez(
                                fontSize: ResponsiveUtils.getResponsiveText(context, 14),
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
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
                                selectedLanguage == 'Bahasa Melayu' ? '-atau-' : '-or-',
                                style: GoogleFonts.sanchez(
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

                        // Login as Guest Button
                        SizedBox(
                          width: double.infinity,
                          height: ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 44),
                          child: OutlinedButton(
                            onPressed: _handleGuestLogin,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFD04868), width: 2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                                ),
                              ),
                            ),
                            child: Text(
                              selectedLanguage == 'Bahasa Melayu' ? 'Log Masuk Sebagai Tetamu' : 'Login as Guest',
                              style: GoogleFonts.sanchez(
                                fontSize: ResponsiveUtils.getResponsiveText(context, 13),
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFD04868),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),

                        // Find Us On Section
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                selectedLanguage == 'Bahasa Melayu' ? 'Ikut Kami Di' : 'Find Us On',
                                style: GoogleFonts.roboto(
                                  fontSize: ResponsiveUtils.getResponsiveText(context, 11),
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black54,
                                ),
                              ),
                              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 8)),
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
          ],
        ),
      ),

          // Bookmark Tabs on the right side
          SafeArea(
            child: Stack(
              children: [
                _buildBookmarkTab(
                  label: selectedLanguage == 'Bahasa Melayu' ? 'Tentang Kami' : 'About Us',
                  onTap: _showAboutUs,
                  topPosition: 20,
                  color: const Color(0xFFD04868),
                ),
                _buildBookmarkTab(
                  label: selectedLanguage == 'Bahasa Melayu' ? 'Notis Privasi' : 'Privacy Notice',
                  onTap: _showPrivacyNotice,
                  topPosition: 85,
                  color: const Color(0xFF5D4A4F),
                ),
                _buildBookmarkTab(
                  label: selectedLanguage == 'Bahasa Melayu' ? 'Versi' : 'Version',
                  onTap: _showVersionInfo,
                  topPosition: 150,
                  color: Colors.grey.shade600,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
