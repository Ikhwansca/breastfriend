import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // Import the generated Firebase options file
import 'package:intl/date_symbol_data_local.dart';
import 'package:breastfriend/splashscreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    debugPrint("🔄 Initializing Firebase...");
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint("✅ Firebase initialized successfully");

    debugPrint("🔄 Initializing Date Formatting...");
    await initializeDateFormatting('ms', null);
    debugPrint("✅ Date Formatting initialized successfully");

    runApp(const MyApp());
  } catch (e) {
    debugPrint("❌ Firebase Initialization Error: $e");
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('Failed to initialize Firebase: $e'),
        ),
      ),
    ));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFD04868),
        fontFamily: 'sanchez',
      ),
      home: const SplashScreen(),
    );
  }
}
