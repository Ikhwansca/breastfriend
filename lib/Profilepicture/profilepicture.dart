import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:breastfriend/utils/responsive_utils.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final Color editButtonColor = const Color(0xFF5D4A4F);
  final Color deleteButtonColor = Colors.red;

  bool _isEditing = false;
  bool _isLoading = true;
  bool isSwitched = false;
  String _userLanguage = 'English';

  String _userName = 'Guest';
  String _userEmail = 'guest@example.com';
  String _userGender = 'UNKNOWN';
  String _birthDate = 'N/A';
  String _profilePictureUrl = 'assets/icon/default.png';

  @override
  void initState() {
    super.initState();
    _loadLanguagePreference();
    _initializeNotifications();
    _fetchUserProfile();
  }

  Future<void> _loadLanguagePreference() async {
    String? savedLanguage = await _secureStorage.read(key: 'language');
    setState(() {
      _userLanguage = savedLanguage ?? 'English';
      globals.appLanguage = _userLanguage;
    });
  }

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  void _initializeNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {},
    );
  }

  void _updateReminderStatus(bool value) {
    setState(() {
      isSwitched = value;
    });

    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'Reminder': value,
      }).then((_) {
        if (value) {
          _sendReminderEnabledNotification();
        } else {
          flutterLocalNotificationsPlugin.cancelAll();
        }
      }).catchError((error) {
        debugPrint('Failed to update reminder in Firestore: $error');
      });
    }
  }

  Future<void> _sendReminderEnabledNotification() async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'reminder_channel',
      'Reminder Notifications',
      channelDescription: 'Notifies when reminders are enabled',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.show(
      0,
      'Pemberitahuan Pemeriksaan Kendiri',
      'Anda telah mengaktifkan peringatan untuk pemeriksaan kendiri.',
      platformChannelSpecifics,
    );
  }

  Future<void> _fetchUserProfile() async {
    setState(() {
      _isLoading = true;
    });

    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          setState(() {
            _userName = userDoc['userName'] ?? 'Unknown';
            _userEmail = userDoc['email'] ?? 'Unknown';
            _userGender = userDoc['gender'] ?? 'UNKNOWN';
            _birthDate = userDoc['birthday'] ?? 'N/A';
            isSwitched = userDoc['Reminder'] ?? false;

            _profilePictureUrl = (_userGender.toUpperCase() == 'MALE' ||
                    _userGender.toUpperCase() == 'LELAKI')
                ? 'assets/icon/male.webp'
                : 'assets/icon/female.png';
          });
        }
      } catch (e) {
        debugPrint('Error fetching user profile: $e');
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _userLanguage == 'Bahasa Melayu' ? 'Profil Saya' : 'My Profile',
          style: GoogleFonts.sanchez(
            fontSize: ResponsiveUtils.getResponsiveText(context, 22),
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: editButtonColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(
          color: Colors.white,
          size: ResponsiveUtils.getResponsiveIcon(context, 24),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isTablet ? 600 : double.infinity,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.getResponsivePadding(context, 24),
                    vertical: ResponsiveUtils.getResponsivePadding(context, 16),
                  ),
                  child: SingleChildScrollView(
                    child: _buildViewContent(context),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildViewContent(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;

    return Column(
      children: [
        _buildAvatar(),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),

        // User name
        Text(
          _userName,
          style: GoogleFonts.sanchez(
            fontSize: ResponsiveUtils.getResponsiveText(context, 24),
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 8)),

        // User email
        Text(
          _userEmail,
          style: GoogleFonts.sanchez(
            fontSize: ResponsiveUtils.getResponsiveText(context, 18),
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 8)),

        // Birthdate
        Text(
          _userLanguage == 'Bahasa Melayu'
              ? 'Tarikh Lahir: $_birthDate'
              : 'Birthdate: $_birthDate',
          style: GoogleFonts.sanchez(
            fontSize: ResponsiveUtils.getResponsiveText(context, 18),
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, isSmallScreen ? 20 : 32)),

        // Reminder card
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.getResponsivePadding(context, 16),
          ),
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
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              padding: EdgeInsets.all(ResponsiveUtils.getResponsivePadding(context, 16)),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: ResponsiveUtils.getResponsiveIcon(context, 40),
                    color: Colors.black87,
                  ),
                  SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userLanguage == 'Bahasa Melayu'
                              ? "Ingatkan saya untuk pemeriksaan bulanan?"
                              : "Remind me for monthly checkups?",
                          style: GoogleFonts.sanchez(
                            fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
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
                            SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 8)),
                            Text(
                              _userLanguage == 'Bahasa Melayu'
                                  ? (isSwitched ? 'Ya' : 'Tidak')
                                  : (isSwitched ? 'Yes' : 'No'),
                              style: TextStyle(
                                fontSize: ResponsiveUtils.getResponsiveText(context, 14),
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
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),

        // Language switch button
        SizedBox(
          width: double.infinity,
          height: ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 50),
          child: ElevatedButton(
            onPressed: _changeLanguage,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.getResponsiveBorderRadius(context, 10),
                ),
              ),
            ),
            child: Text(
              _userLanguage == 'English'
                  ? 'Switch to Bahasa Melayu'
                  : 'Tukar ke Bahasa Inggeris',
              style: GoogleFonts.sanchez(
                fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                color: Colors.white,
              ),
            ),
          ),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),

        if (_userName != 'Guest') ...[
          // Edit Profile Button
          SizedBox(
            width: double.infinity,
            height: ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 50),
            child: ElevatedButton(
              onPressed: () => _showEditProfileDialog(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: editButtonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    ResponsiveUtils.getResponsiveBorderRadius(context, 10),
                  ),
                ),
              ),
              child: Text(
                _userLanguage == 'Bahasa Melayu' ? 'Sunting Profil' : 'Edit Profile',
                style: GoogleFonts.sanchez(
                  fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),

          // Delete Account Button
          SizedBox(
            width: double.infinity,
            height: ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 50),
            child: ElevatedButton(
              onPressed: () => _showDeleteConfirmationDialog(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: deleteButtonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    ResponsiveUtils.getResponsiveBorderRadius(context, 10),
                  ),
                ),
              ),
              child: Text(
                _userLanguage == 'Bahasa Melayu' ? 'Padam Akaun' : 'Delete Account',
                style: GoogleFonts.sanchez(
                  fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),
      ],
    );
  }

  Widget _buildAvatar() {
    int currentLevel = 1;
    int currentXP = 0;
    int maxXP = 10;
    double progress = currentXP / maxXP;

    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;

    double avatarSize = isSmallScreen ? 130 : 160;
    double progressSize = avatarSize + 20;

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: progressSize,
              height: progressSize,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: ResponsiveUtils.getResponsiveWidth(context, 8),
                backgroundColor: Colors.grey[300],
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5D4A4F)),
              ),
            ),
            CircleAvatar(
              radius: avatarSize / 2,
              backgroundImage: AssetImage(_profilePictureUrl),
              backgroundColor: Colors.grey[300],
            ),
            Positioned(
              bottom: 0,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.getResponsivePadding(context, 12),
                  vertical: ResponsiveUtils.getResponsivePadding(context, 4),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF5D4A4F),
                  borderRadius: BorderRadius.circular(
                    ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                  ),
                ),
                child: Text(
                  '$currentXP/$maxXP XP',
                  style: GoogleFonts.sanchez(
                    fontSize: ResponsiveUtils.getResponsiveText(context, 14),
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),
        Text(
          _userLanguage == 'Bahasa Melayu' ? 'Tahap $currentLevel' : 'Level $currentLevel',
          style: GoogleFonts.sanchez(
            fontSize: ResponsiveUtils.getResponsiveText(context, 20),
            fontWeight: FontWeight.bold,
            color: const Color(0xFF5D4A4F),
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(
            _userLanguage == 'Bahasa Melayu' ? 'Padam Akaun' : 'Delete Account',
            style: GoogleFonts.sanchez(
              fontSize: ResponsiveUtils.getResponsiveText(context, 20),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            _userLanguage == 'Bahasa Melayu'
                ? 'Adakah anda pasti mahu memadam akaun anda? Tindakan ini tidak boleh dibatalkan.'
                : 'Are you sure you want to delete your account? This action cannot be undone.',
            style: GoogleFonts.sanchez(
              fontSize: ResponsiveUtils.getResponsiveText(context, 16),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                _userLanguage == 'Bahasa Melayu' ? 'Batal' : 'Cancel',
                style: GoogleFonts.sanchez(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () async {
                User? user = FirebaseAuth.instance.currentUser;
                if (user != null) {
                  await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
                  await user.delete();
                  await FirebaseAuth.instance.signOut();
                  Navigator.of(dialogContext).pop();
                  Navigator.of(context).pushReplacementNamed('/welcome');
                }
              },
              child: Text(
                _userLanguage == 'Bahasa Melayu' ? 'Padam' : 'Delete',
                style: GoogleFonts.sanchez(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    TextEditingController nameController = TextEditingController(text: _userName);
    TextEditingController emailController = TextEditingController(text: _userEmail);
    TextEditingController birthDateController = TextEditingController(text: _birthDate);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.getResponsiveBorderRadius(context, 20),
            ),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(ResponsiveUtils.getResponsivePadding(context, 20)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    _userLanguage == 'Bahasa Melayu' ? 'Sunting Profil' : 'Edit Profile',
                    style: GoogleFonts.sanchez(
                      fontSize: ResponsiveUtils.getResponsiveText(context, 22),
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),

                  _buildInputField(
                    label: _userLanguage == 'Bahasa Melayu' ? 'Nama' : 'Name',
                    controller: nameController,
                  ),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 15)),

                  _buildInputField(
                    label: 'Email',
                    controller: emailController,
                  ),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 15)),

                  _buildInputField(
                    label: _userLanguage == 'Bahasa Melayu' ? 'Tarikh Lahir' : 'Birthdate',
                    controller: birthDateController,
                  ),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 30)),

                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 50),
                        child: ElevatedButton(
                          onPressed: () async {
                            await _saveProfileChanges(
                              nameController.text,
                              emailController.text,
                              birthDateController.text,
                            );
                            Navigator.of(dialogContext).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: editButtonColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                              ),
                            ),
                          ),
                          child: Text(
                            _userLanguage == 'Bahasa Melayu' ? 'Simpan' : 'Save',
                            style: GoogleFonts.sanchez(
                              fontSize: ResponsiveUtils.getResponsiveText(context, 18),
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 15)),
                      SizedBox(
                        width: double.infinity,
                        height: ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 50),
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                ResponsiveUtils.getResponsiveBorderRadius(context, 12),
                              ),
                            ),
                          ),
                          child: Text(
                            _userLanguage == 'Bahasa Melayu' ? 'Batal' : 'Cancel',
                            style: GoogleFonts.sanchez(
                              fontSize: ResponsiveUtils.getResponsiveText(context, 18),
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInputField({required String label, required TextEditingController controller}) {
    return TextField(
      controller: controller,
      style: GoogleFonts.sanchez(
        fontSize: ResponsiveUtils.getResponsiveText(context, 16),
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.sanchez(
          fontSize: ResponsiveUtils.getResponsiveText(context, 14),
          color: Colors.grey[700],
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
    );
  }

  Future<void> _saveProfileChanges(String newName, String newEmail, String newBirthDate) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'userName': newName,
        'email': newEmail,
        'birthday': newBirthDate,
      });

      setState(() {
        _userName = newName;
        _userEmail = newEmail;
        _birthDate = newBirthDate;
      });
    }
  }

  void _changeLanguage() {
    String newLanguage = _userLanguage == 'English' ? 'Bahasa Melayu' : 'English';
    String confirmMessage = newLanguage == 'Bahasa Melayu'
        ? 'Tukar bahasa aplikasi kepada Bahasa Melayu?'
        : 'Change app language to English?';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            _userLanguage == 'English'
                ? 'Confirm Language Change'
                : 'Sahkan Pertukaran Bahasa',
            style: GoogleFonts.sanchez(
              fontWeight: FontWeight.bold,
              fontSize: ResponsiveUtils.getResponsiveText(context, 18),
            ),
          ),
          content: Text(
            confirmMessage,
            style: GoogleFonts.sanchez(
              fontSize: ResponsiveUtils.getResponsiveText(context, 16),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                _userLanguage == 'English' ? 'Cancel' : 'Batal',
                style: GoogleFonts.sanchez(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () async {
                await _secureStorage.write(key: 'language', value: newLanguage);

                setState(() {
                  _userLanguage = newLanguage;
                  globals.appLanguage = newLanguage;
                });

                if (mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: Text(
                _userLanguage == 'English' ? 'Change' : 'Tukar',
                style: GoogleFonts.sanchez(
                  color: Colors.pinkAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
