import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:another_flushbar/flushbar.dart';
import 'package:breastfriend/utils/responsive_utils.dart';
import 'package:breastfriend/globals.dart' as globals;

class LoginSlider extends StatefulWidget {
  final VoidCallback onLogin;

  const LoginSlider({Key? key, required this.onLogin}) : super(key: key);

  @override
  _LoginSliderState createState() => _LoginSliderState();
}

class _LoginSliderState extends State<LoginSlider> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _usernameController.text = prefs.getString('username') ?? '';
      _passwordController.text = prefs.getString('password') ?? '';
      _rememberMe = prefs.getBool('rememberMe') ?? false;
    });
  }

  Future<void> _saveCredentials() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setString('username', _usernameController.text);
      await prefs.setString('password', _passwordController.text);
      await prefs.setBool('rememberMe', _rememberMe);
    } else {
      await prefs.remove('username');
      await prefs.remove('password');
      await prefs.remove('rememberMe');
    }
  }

  Future<void> _login() async {
    // Validate empty fields first
    if (_usernameController.text.trim().isEmpty) {
      _showErrorFlushbar('Please enter your email address.');
      return;
    }
    if (_passwordController.text.trim().isEmpty) {
      _showErrorFlushbar('Please enter your password.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _usernameController.text.trim(),
        password: _passwordController.text.trim(),
      );

      await _saveCredentials();
      widget.onLogin();
    } on FirebaseAuthException catch (e) {
      _showErrorFlushbar(_getDetailedErrorMessage(e.code));
    } catch (e) {
      // Handle any other errors
      _showErrorFlushbar('Login failed: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _getDetailedErrorMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'The email format is invalid. Please enter a valid email address.';
      case 'user-not-found':
        return 'No account found with this email. Please check your email or sign up.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password. Please check your credentials.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please wait a few minutes before trying again.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled. Please contact support.';
      default:
        return 'Login failed. Please check your email and password.';
    }
  }

  void _showErrorFlushbar(String message) {
    Flushbar(
      message: message,
      margin: EdgeInsets.all(ResponsiveUtils.getResponsivePadding(context, 10)),
      borderRadius: BorderRadius.circular(ResponsiveUtils.getResponsiveBorderRadius(context, 10)),
      duration: const Duration(seconds: 4),
      backgroundColor: Colors.redAccent,
      flushbarPosition: FlushbarPosition.TOP,
      icon: Icon(
        Icons.error_outline,
        size: ResponsiveUtils.getResponsiveIcon(context, 28),
        color: Colors.white,
      ),
      messageText: Text(
        message,
        style: GoogleFonts.sanchez(
          fontSize: ResponsiveUtils.getResponsiveText(context, 16),
          color: Colors.white,
        ),
      ),
    ).show(context);
  }

  void _showSuccessFlushbar(String message) {
    Flushbar(
      message: message,
      margin: EdgeInsets.all(ResponsiveUtils.getResponsivePadding(context, 10)),
      borderRadius: BorderRadius.circular(ResponsiveUtils.getResponsiveBorderRadius(context, 10)),
      duration: const Duration(seconds: 4),
      backgroundColor: Colors.green,
      flushbarPosition: FlushbarPosition.TOP,
      icon: Icon(
        Icons.check_circle_outline,
        size: ResponsiveUtils.getResponsiveIcon(context, 28),
        color: Colors.white,
      ),
      messageText: Text(
        message,
        style: GoogleFonts.sanchez(
          fontSize: ResponsiveUtils.getResponsiveText(context, 16),
          color: Colors.white,
        ),
      ),
    ).show(context);
  }

  String _translate(String english, String malay) {
    return globals.appLanguage == 'Bahasa Melayu' ? malay : english;
  }

  void _showForgotPasswordDialog() {
    final TextEditingController resetEmailController = TextEditingController();
    resetEmailController.text = _usernameController.text.trim();
    bool isResetting = false;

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
                  padding: EdgeInsets.all(ResponsiveUtils.getResponsivePadding(context, 24)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(ResponsiveUtils.getResponsiveBorderRadius(context, 20)),
                      topRight: Radius.circular(ResponsiveUtils.getResponsiveBorderRadius(context, 20)),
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
                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),
                      Center(
                        child: Icon(
                          Icons.lock_reset,
                          size: ResponsiveUtils.getResponsiveIcon(context, 60),
                          color: const Color(0xFFD04868),
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),
                      Center(
                        child: Text(
                          _translate('Forgot Password?', 'Lupa Kata Laluan?'),
                          style: GoogleFonts.sanchez(
                            fontSize: ResponsiveUtils.getResponsiveText(context, 22),
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 12)),
                      Center(
                        child: Text(
                          _translate(
                            'Enter your email address and we\'ll send you a link to reset your password.',
                            'Masukkan alamat e-mel anda dan kami akan menghantar pautan untuk menetapkan semula kata laluan anda.',
                          ),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.sanchez(
                            fontSize: ResponsiveUtils.getResponsiveText(context, 14),
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),
                      TextField(
                        controller: resetEmailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: _translate('Email', 'E-mel'),
                          labelStyle: GoogleFonts.sanchez(
                            fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                          ),
                          hintText: _translate('example@email.com', 'contoh@email.com'),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                            ),
                            borderSide: const BorderSide(color: Color(0xFFD04868), width: 2),
                          ),
                          prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFFD04868)),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: ResponsiveUtils.getResponsivePadding(context, 16),
                            vertical: ResponsiveUtils.getResponsivePadding(context, 14),
                          ),
                        ),
                        style: GoogleFonts.sanchez(
                          fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),
                      SizedBox(
                        width: double.infinity,
                        height: ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 50),
                        child: ElevatedButton(
                          onPressed: isResetting
                              ? null
                              : () async {
                                  final email = resetEmailController.text.trim();

                                  if (email.isEmpty) {
                                    Navigator.pop(context);
                                    _showErrorFlushbar(_translate(
                                      'Please enter your email address.',
                                      'Sila masukkan alamat e-mel anda.',
                                    ));
                                    return;
                                  }

                                  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                                  if (!emailRegex.hasMatch(email)) {
                                    Navigator.pop(context);
                                    _showErrorFlushbar(_translate(
                                      'Invalid email format.',
                                      'Format e-mel tidak sah.',
                                    ));
                                    return;
                                  }

                                  setModalState(() {
                                    isResetting = true;
                                  });

                                  try {
                                    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                                    if (!mounted) return;
                                    Navigator.pop(context);
                                    _showSuccessFlushbar(_translate(
                                      'Password reset email sent! Check your inbox.',
                                      'E-mel tetapan semula kata laluan dihantar! Semak peti masuk anda.',
                                    ));
                                  } on FirebaseAuthException catch (e) {
                                    if (!mounted) return;
                                    setModalState(() {
                                      isResetting = false;
                                    });
                                    Navigator.pop(context);
                                    _showErrorFlushbar(_getResetPasswordErrorMessage(e.code));
                                  } catch (e) {
                                    if (!mounted) return;
                                    setModalState(() {
                                      isResetting = false;
                                    });
                                    Navigator.pop(context);
                                    _showErrorFlushbar(_translate(
                                      'An error occurred. Please try again.',
                                      'Ralat berlaku. Sila cuba lagi.',
                                    ));
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD04868),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                              ),
                            ),
                          ),
                          child: isResetting
                              ? SizedBox(
                                  width: ResponsiveUtils.getResponsiveIcon(context, 24),
                                  height: ResponsiveUtils.getResponsiveIcon(context, 24),
                                  child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : Text(
                                  _translate('SEND RESET LINK', 'HANTAR PAUTAN TETAPAN SEMULA'),
                                  style: GoogleFonts.sanchez(
                                    fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            _translate('Back to Login', 'Kembali ke Log Masuk'),
                            style: GoogleFonts.sanchez(
                              fontSize: ResponsiveUtils.getResponsiveText(context, 14),
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ),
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

  String _getResetPasswordErrorMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return _translate(
          'The email format is invalid.',
          'Format e-mel tidak sah.',
        );
      case 'user-not-found':
        return _translate(
          'No account found with this email address.',
          'Tiada akaun ditemui dengan alamat e-mel ini.',
        );
      case 'too-many-requests':
        return _translate(
          'Too many requests. Please wait a few minutes before trying again.',
          'Terlalu banyak permintaan. Sila tunggu beberapa minit sebelum mencuba lagi.',
        );
      default:
        return _translate(
          'Failed to send reset email. Please try again.',
          'Gagal menghantar e-mel tetapan semula. Sila cuba lagi.',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight * 0.5,
                  maxHeight: constraints.maxHeight * (isSmallScreen ? 0.75 : 0.65),
                ),
                padding: EdgeInsets.all(ResponsiveUtils.getResponsivePadding(context, 20)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(ResponsiveUtils.getResponsiveBorderRadius(context, 20)),
                    topRight: Radius.circular(ResponsiveUtils.getResponsiveBorderRadius(context, 20)),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      spreadRadius: 1,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Text(
                        _translate('Login', 'Log Masuk'),
                        style: GoogleFonts.sanchez(
                          fontSize: ResponsiveUtils.getResponsiveText(context, 24),
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),

                    // Username Input
                    TextField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        labelText: _translate('Email', 'E-mel'),
                        labelStyle: GoogleFonts.sanchez(
                          fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: ResponsiveUtils.getResponsivePadding(context, 16),
                          vertical: ResponsiveUtils.getResponsivePadding(context, 12),
                        ),
                      ),
                      style: GoogleFonts.sanchez(
                        fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 15)),

                    // Password Input
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: _translate('Password', 'Kata Laluan'),
                        labelStyle: GoogleFonts.sanchez(
                          fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: ResponsiveUtils.getResponsivePadding(context, 16),
                          vertical: ResponsiveUtils.getResponsivePadding(context, 12),
                        ),
                      ),
                      style: GoogleFonts.sanchez(
                        fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 15)),

                    // Remember Me and Forgot Password Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            SizedBox(
                              width: ResponsiveUtils.getResponsiveIcon(context, 24),
                              height: ResponsiveUtils.getResponsiveIcon(context, 24),
                              child: Checkbox(
                                value: _rememberMe,
                                onChanged: (value) {
                                  setState(() {
                                    _rememberMe = value ?? false;
                                  });
                                },
                              ),
                            ),
                            SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 8)),
                            Text(
                              _translate('Remember Me', 'Ingat Saya'),
                              style: GoogleFonts.sanchez(
                                fontSize: ResponsiveUtils.getResponsiveText(context, 14),
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: _showForgotPasswordDialog,
                          child: Text(
                            _translate('Forgot Password?', 'Lupa Kata Laluan?'),
                            style: GoogleFonts.sanchez(
                              fontSize: ResponsiveUtils.getResponsiveText(context, 14),
                              color: const Color(0xFFD04868),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),

                    // Login Button
                    SizedBox(
                      width: double.infinity,
                      height: ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 50),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD04868),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                            ),
                          ),
                        ),
                        child: _isLoading
                            ? SizedBox(
                                width: ResponsiveUtils.getResponsiveIcon(context, 24),
                                height: ResponsiveUtils.getResponsiveIcon(context, 24),
                                child: const CircularProgressIndicator(color: Colors.white),
                              )
                            : Text(
                                _translate('LOGIN', 'LOG MASUK'),
                                style: GoogleFonts.sanchez(
                                  fontSize: ResponsiveUtils.getResponsiveText(context, 18),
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
          );
        },
      ),
    );
  }
}
