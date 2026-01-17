import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/Guidebook/riskdata.dart';

class RiskPage extends StatefulWidget {
  const RiskPage({Key? key}) : super(key: key);

  @override
  _RiskPageState createState() => _RiskPageState();
}

class _RiskPageState extends State<RiskPage> {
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
        backgroundColor: Colors.transparent, // Make the app bar transparent
        elevation: 0, // Remove shadow
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black), // Back button icon
          onPressed: () {
            Navigator.pop(context); // Navigate back to the previous screen
          },
        ),
      ),
      body: Stack(

        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: riskImageList.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Container(
                width: screenWidth,
                height: screenHeight,
                color: Color(0xFFf1f1f1),  // Background color
                child: Center(
                  child: Image.asset(
                    riskImageList[index],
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
                  value: (_currentIndex + 1) / riskImageList.length,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.pink),
                  minHeight: 8.0,
                ),
                const SizedBox(height: 10),
                Text(
                  '${_currentIndex + 1} / ${riskImageList.length}',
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
                if (_currentIndex == riskImageList.length - 1) {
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
                _currentIndex == riskImageList.length - 1 ? 'Selesai' : 'Teruskan',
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
