import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:breastfriend/Registration/getstarted.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState(); // Ensure Firebase is initialized before loading the screen

    _controller = VideoPlayerController.asset('assets/homepage/splash.mp4')
      ..initialize().then((_) {
        if (mounted) {
          setState(() {}); // Only update UI when necessary
        }
        _controller.play(); // Start playing after initialization
      });

    _controller.setLooping(false);
    _controller.addListener(() {
      if (_controller.value.isInitialized &&
          _controller.value.position >= _controller.value.duration - const Duration(milliseconds: 200)) {
        _navigateToNext();
      }
    });
  }


  void _navigateToNext() {
    if (mounted) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) { // Ensure the widget is still there
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 500),
              pageBuilder: (context, animation, secondaryAnimation) => const RegisterPage(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
            ),
          );
        }
      });
    }
  }


  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isLandscape = screenSize.width > screenSize.height;

    // Calculate video size based on orientation
    double videoScale;
    if (isLandscape) {
      // Smaller in landscape mode
      videoScale = 0.5;
    } else {
      // Portrait mode with padding
      videoScale = 0.85;
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF3F3), // Soft Pink
              Color(0xFFFDEDE5), // Nude Tone
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: _controller.value.isInitialized
                ? Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isLandscape ? 40 : 20,
                      vertical: isLandscape ? 20 : 40,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isLandscape
                            ? screenSize.width * videoScale
                            : screenSize.width * videoScale,
                        maxHeight: isLandscape
                            ? screenSize.height * 0.8
                            : screenSize.height * videoScale,
                      ),
                      child: AspectRatio(
                        aspectRatio: _controller.value.aspectRatio,
                        child: VideoPlayer(_controller),
                      ),
                    ),
                  )
                : const CircularProgressIndicator(
                    color: Color(0xFFD04868),
                  ),
          ),
        ),
      ),
    );
  }
}
