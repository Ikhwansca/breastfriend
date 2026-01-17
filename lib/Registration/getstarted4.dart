import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:breastfriend/WelcomeScreen/welcomescreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:breastfriend/HomePage/homepage.dart';
import 'package:breastfriend/Registration/registration_progress_bar.dart';
import 'package:breastfriend/utils/responsive_utils.dart';

class SetUpAccountPage extends StatefulWidget {
  final String userName;
  final String gender;
  final String birthday;

  const SetUpAccountPage({
    Key? key,
    required this.userName,
    required this.gender,
    required this.birthday,
  }) : super(key: key);

  @override
  State<SetUpAccountPage> createState() => _SetUpAccountPageState();
}

class _SetUpAccountPageState extends State<SetUpAccountPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool agreedToTerms = false;
  bool isPasswordVisible = false;
  bool isLoading = false;

  String _translate(String en, String ms) {
    return globals.appLanguage == 'English' ? en : ms;
  }

  void _showTermsAndConditions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_translate("Terms and Conditions", "Terma dan Syarat")),
        content: Text(
          _translate(
            "By registering, you agree to our Terms and Conditions.",
            "Dengan mendaftar, anda bersetuju dengan Terma dan Syarat kami.",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_translate("Close", "Tutup")),
          ),
        ],
      ),
    );
  }




  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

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
                        child: RegistrationProgressBar(currentStep: 4),
                      ),
                      SizedBox(width: ResponsiveUtils.getResponsiveIcon(context, 40)),
                    ],
                  ),

                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),

                  // Form Container
                  Container(
                    padding: EdgeInsets.all(20 * scaleFactor),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12 * scaleFactor),
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Center(
                          child: Text(
                            _translate("Set Up Your Account", "Tetapkan Akaun Anda"),
                            style: GoogleFonts.sanchez(
                              fontSize: 24 * scaleFactor,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        SizedBox(height: 20 * scaleFactor),

                        // Email Input
                        _buildLabel(_translate("Email Address", "Alamat Emel"), scaleFactor),
                        _buildInputField(
                          controller: emailController,
                          hint: _translate("Enter Email", "Masukkan Emel"),
                          obscureText: false,
                          scaleFactor: scaleFactor,
                        ),
                        SizedBox(height: 15 * scaleFactor),

                        // Password Input
                        _buildLabel(_translate("Password", "Kata Laluan"), scaleFactor),
                        _buildPasswordField(scaleFactor),
                        SizedBox(height: 20 * scaleFactor),

                        // Terms and Conditions
                        _buildTermsCheckbox(scaleFactor),
                        SizedBox(height: 20 * scaleFactor),

                        // Register Button
                        SizedBox(
                          width: screenWidth,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _showUserCardDialog,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD04868),
                              padding: EdgeInsets.symmetric(vertical: 15 * scaleFactor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12 * scaleFactor),
                              ),
                            ),
                            child: isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Text(
                              _translate("Register", "Daftar"),
                              style: GoogleFonts.sanchez(
                                fontSize: 18 * scaleFactor,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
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
      ),
    );
  }

  Widget _buildLabel(String text, double scaleFactor) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5 * scaleFactor),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.sanchez(
            fontSize: 16 * scaleFactor,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildLabelWithIcon({
    required String label,
    required IconData icon,
    required double scaleFactor,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5 * scaleFactor),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.black, size: 20 * scaleFactor), // Icon
            SizedBox(width: 8 * scaleFactor), // Spacing between icon and text
            Text(
              label,
              style: GoogleFonts.sanchez(
                fontSize: 16 * scaleFactor,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required bool obscureText,
    required double scaleFactor,
  }) {
    return SizedBox(
      width: 300 * scaleFactor,
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        style: GoogleFonts.sanchez(fontSize: 16 * scaleFactor, color: Colors.black87),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.sanchez(fontSize: 16 * scaleFactor, color: Colors.grey),
          contentPadding: EdgeInsets.symmetric(vertical: 15 * scaleFactor, horizontal: 20 * scaleFactor),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12 * scaleFactor),
            borderSide: const BorderSide(color: Colors.black, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12 * scaleFactor),
            borderSide: const BorderSide(color: Colors.black, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField(double scaleFactor) {
    return SizedBox(
      width: 300 * scaleFactor,
      child: TextField(
        controller: passwordController,
        obscureText: !isPasswordVisible,
        style: GoogleFonts.sanchez(fontSize: 16 * scaleFactor),
        decoration: InputDecoration(
          hintText: _translate("Enter Password", "Masukkan Kata Laluan"),
          hintStyle: GoogleFonts.sanchez(fontSize: 16 * scaleFactor, color: Colors.grey),
          suffixIcon: IconButton(
            icon: Icon(
              isPasswordVisible ? Icons.visibility : Icons.visibility_off,
              color: Colors.black54,
            ),
            onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12 * scaleFactor),
            borderSide: const BorderSide(color: Colors.black, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12 * scaleFactor),
            borderSide: const BorderSide(color: Colors.black, width: 2),
          ),
        ),
      ),
    );
  }



  Widget _buildTermsCheckbox(double scaleFactor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: agreedToTerms,
          onChanged: (value) => setState(() => agreedToTerms = value ?? false),
          activeColor: const Color(0xFFD04868),
        ),
        Expanded(
          child: GestureDetector(
            onTap: _showTermsAndConditions,
            child: Text(
              _translate("I agree to the Terms and Conditions.", "Saya bersetuju dengan Terma dan Syarat."),
              style: GoogleFonts.sanchez(
                fontSize: 14 * scaleFactor,
                color: Colors.blue,
                decoration: TextDecoration.underline,
              ),
              softWrap: true,
              maxLines: 2,
              overflow: TextOverflow.visible,
            ),
          ),
        ),
      ],
    );
  }

  void _showUserCardDialog() {
    String avatarAsset = widget.gender == 'MALE' || widget.gender == 'LELAKI'
        ? 'assets/icon/male.webp'
        : 'assets/icon/female.png';

    bool localPasswordVisible = isPasswordVisible;

    showDialog(
      context: context,
      builder: (context) => Center(
        child: SizedBox(
          width: 800,
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: StatefulBuilder(
                builder: (context, setDialogState) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Spacer(),
                        CircleAvatar(
                          radius: 120,
                          backgroundImage: AssetImage(avatarAsset),
                          backgroundColor: Colors.white,
                        ),
                        Spacer(),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          widget.userName,
                          style: GoogleFonts.sanchez(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          widget.birthday,
                          style: GoogleFonts.sanchez(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _translate("Email Address", "Alamat Emel"),
                      style: GoogleFonts.sanchez(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black87, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        emailController.text.isNotEmpty
                            ? emailController.text
                            : _translate("No Email Entered", "Tiada Emel Dimasukkan"),
                        style: GoogleFonts.sanchez(
                          fontSize: 20,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _translate("Password", "Kata Laluan"),
                      style: GoogleFonts.sanchez(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black87, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            localPasswordVisible
                                ? passwordController.text
                                : '*' * passwordController.text.length,
                            style: GoogleFonts.sanchez(
                              fontSize: 24,
                              color: Colors.black87,
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              localPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.black54,
                            ),
                            onPressed: () {
                              setDialogState(() {
                                localPasswordVisible = !localPasswordVisible;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _onRegister(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD04868),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          _translate("Register", "Daftar"),
                          style: GoogleFonts.sanchez(
                            fontSize: 18,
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
      ),
    );
  }





  void _onRegister() async {
    if (!agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _translate(
              "You must agree to the Terms and Conditions.",
              "Anda mesti bersetuju dengan Terma dan Syarat.",
            ),
            style: GoogleFonts.sanchez(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _translate(
              "Email and Password are required.",
              "Emel dan Kata Laluan diperlukan.",
            ),
            style: GoogleFonts.sanchez(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Firebase Authentication - Create User
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      // Save additional user information to Firestore
      await FirebaseFirestore.instance
          .collection('users') // Firestore collection name
          .doc(userCredential.user!.uid) // Document ID is the user ID
          .set({
        'userId': userCredential.user!.uid,
        'email': emailController.text.trim(),
        'userName': widget.userName,
        'gender': widget.gender,
        'birthday': widget.birthday,
        'registrationTime': FieldValue.serverTimestamp(), // Save server time
      });

      setState(() {
        isLoading = false;
      });

      // Close the dialog if open
      Navigator.of(context).pop();

      // Navigate to the homepage
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => HomePage()),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        isLoading = false;
      });

      String errorMessage = _translate(
        "Something went wrong. Please try again.",
        "Terdapat masalah. Sila cuba semula.",
      );

      if (e.code == 'email-already-in-use') {
        errorMessage = _translate(
          "This email is already registered.",
          "Emel ini sudah didaftarkan.",
        );
      } else if (e.code == 'weak-password') {
        errorMessage = _translate(
          "The password is too weak.",
          "Kata laluan terlalu lemah.",
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage, style: GoogleFonts.sanchez()),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _translate("Something went wrong. Please try again.",
                "Terdapat masalah. Sila cuba semula."),
            style: GoogleFonts.sanchez(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }
}
