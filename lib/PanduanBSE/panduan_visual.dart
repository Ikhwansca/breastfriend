import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/utils/skeleton_loading.dart';

class BSEVisualPage extends StatefulWidget {
  const BSEVisualPage({Key? key}) : super(key: key);

  @override
  _BSEVisualPageState createState() => _BSEVisualPageState();
}

class _BSEVisualPageState extends State<BSEVisualPage> {
  // PageController to track which page (step) is currently visible
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // List of steps, each with an image, title, and description
  final List<Map<String, String>> steps = [
    {
      'title': 'Langkah 1',
      'image': 'assets/panduanbse/1.png',
      'description':
      'Berdiri di hadapan cermin dengan tangan di sisi badan, kemudian '
          'angkat tangan ke atas kepala untuk memerhatikan bentuk, saiz, dan '
          'penampilan payudara anda. Ini membantu anda mengenali rupa yang normal.',
    },
    {
      'title': 'Langkah 2',
      'image': 'assets/panduanbse/2.png',
      'description':
      'Cari perubahan seperti lekukan, bengkak, atau tekstur kulit yang tidak biasa. '
          'Perhatikan juga sebarang perubahan pada warna atau bentuk puting.',
    },
    {
      'title': 'Langkah 2',
      'image': 'assets/panduanbse/3.png',
      'description':
      'Cari perubahan seperti lekukan, bengkak, atau tekstur kulit yang tidak biasa. '
          'Perhatikan juga sebarang perubahan pada warna atau bentuk puting.',
    },
    // You can add more steps as needed
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheImages();
  }

  void _precacheImages() {
    // Precache all step images for smooth PageView transitions
    final images = steps.map((step) => step['image']!).toList();
    ImagePrecacher.precacheMultiple(context, images);
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
    // Precache adjacent images for smoother swiping
    final images = steps.map((step) => step['image']!).toList();
    ImagePrecacher.precacheForPageView(context, images, index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Move to next page if not the last page; otherwise do something else
  void _handleContinue() {
    if (_currentPage < steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // For example, pop back if on the last slide
      Navigator.pop(context);
      // Or you can loop back to first slide if you prefer:
      // _pageController.jumpToPage(0);
    }
  }

  /// Example of a third button's action: shows a simple info dialog
  void _handleInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Info"),
        content: const Text("Maklumat tambahan mengenai langkah-langkah."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth  = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        width: screenWidth,
        height: screenHeight,
        color: const Color(0xFFF7C3CC), // Same pink background
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // Title at the top
                    Text(
                      "PEMERIKSAAN VISUAL",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.sanchez(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // PAGEVIEW: horizontally scrollable steps
                    SizedBox(
                      height: screenHeight * 0.65, // Your desired height
                      width: screenWidth,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: steps.length,
                        onPageChanged: _onPageChanged,
                        itemBuilder: (context, index) {
                          final step = steps[index];

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Center(
                              // Option A: Use a Container with background image
                              child: Container(
                                width: screenWidth * 0.9,
                                // If you want a fixed height so it’s more of a card shape,
                                // you can set height explicitly (e.g., screenWidth * 0.9)
                                height: screenHeight * 0.9,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  image: DecorationImage(
                                    image: AssetImage(step['image']!),
                                    fit: BoxFit.contain, // Fill the entire container
                                  ),
                                ),
                              ),

                              /*
          // Option B: Use ClipRRect to round the corners of an Image
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              step['image']!,
              width: screenWidth * 0.9,
              height: screenWidth * 0.9,
              fit: BoxFit.cover,
            ),
          ),
          */
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 30),

                    // DOT INDICATOR
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        steps.length,
                            (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            // Pink if active, grey if inactive
                            color: _currentPage == index
                                ? Colors.pinkAccent
                                : Colors.grey,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // BUTTONS: CONTINUE, INFO & KEMBALI
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.9, // same width as your image container
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(color: Colors.black, width: 1),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                      ),
                      onPressed: _handleContinue,
                      child: Text(
                        // Change button text based on last step
                        _currentPage == steps.length - 1 ? "SELESAI" : "TERUSKAN",
                        style: GoogleFonts.sanchez(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),


                  const SizedBox(height: 40),
                  ],
                ),
              ),

              // Top-left back button
              Positioned(
                top: 8,
                left: 8,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withOpacity(0.1),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
