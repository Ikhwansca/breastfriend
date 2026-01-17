import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/Guidebook/symptom_data.dart';

class SymptomPage extends StatefulWidget {
  const SymptomPage({Key? key}) : super(key: key);

  @override
  _SymptomPageState createState() => _SymptomPageState();
}

class _SymptomPageState extends State<SymptomPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero, // Remove default padding
            visualDensity: VisualDensity.compact,
          ),
          onPressed: () => Navigator.pop(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 56), // Match AppBar's leading width
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_back,
                    color: Colors.black,
                    size: 20), // Adjusted icon size
                const SizedBox(width: 2), // Reduced spacing
                Flexible(
                  child: Text('Back',
                      overflow: TextOverflow.ellipsis, // Handle text overflow
                      style: GoogleFonts.sanchez(
                        color: Colors.black,
                        fontSize: 12, // Reduced font size
                        fontWeight: FontWeight.w500,
                      )),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: symptomImageList.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Container(
                width: screenWidth,
                height: screenHeight,
                color: const Color(0xFFFFA2AF), // Background color
                child: Center(
                  child: Image.asset(
                    symptomImageList[index],
                    fit: BoxFit.contain,
                    width: screenWidth * 0.95,
                    height: screenHeight * 0.95,
                  ),
                ),
              );
            },
          ),

          // Progress bar at the bottom
          Positioned(
            bottom: isPortrait ? 100 : 50,
            left: 20,
            right: 20,
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: (_currentIndex + 1) / symptomImageList.length,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.pink),
                  minHeight: 8.0,
                ),
                const SizedBox(height: 10),
                Text(
                  '${_currentIndex + 1} / ${symptomImageList.length}',
                  style: GoogleFonts.sanchez(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Continue button at the bottom
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: () {
                if (_currentIndex == symptomImageList.length - 1) {
                  Navigator.pop(context);
                } else {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.ease,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                _currentIndex == symptomImageList.length - 1 ? 'Finish' : 'Continue',
                style: GoogleFonts.sanchez(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
