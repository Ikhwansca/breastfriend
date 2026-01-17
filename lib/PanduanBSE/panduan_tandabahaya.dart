import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/utils/skeleton_loading.dart';

class BSETandaBahayaPage extends StatefulWidget {
  const BSETandaBahayaPage({Key? key}) : super(key: key);

  @override
  _BSETandaBahayaPageState createState() => _BSETandaBahayaPageState();
}

class _BSETandaBahayaPageState extends State<BSETandaBahayaPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // We have five "steps" (tanda bahaya) here, each with a title, optional image, and description.
  final List<Map<String, String>> steps = [
    {
      'title': 'Tanda 1',
      'image': 'assets/panduanbse/12.png', // Replace with a real asset or remove if not needed
      'description':
      'Ketulan yang berterusan melepasi satu kitaran haid.',
    },
    {
      'title': 'Tanda 2',
      'image': 'assets/panduanbse/13.png',
      'description':
      'Ketulan yang keras, tetap, atau tidak teratur bentuknya.',
    },
    {
      'title': 'Tanda 3',
      'image': 'assets/panduanbse/14.png',
      'description':
      'Berkaitan dengan perubahan kulit (lekukan, kemerahan, bengkak).',
    },
    {
      'title': 'Tanda 4',
      'image': 'assets/panduanbse/15.png',
      'description':
      'Keluarnya cecair dari puting yang berdarah atau berlaku tanpa ditekan.',
    },
    {
      'title': 'Tanda 5',
      'image': 'assets/panduanbse/16.png',
      'description':
      'Sakit yang tidak dapat dijelaskan pada satu payudara.',
    },
    {
      'title': 'Tanda 5',
      'image': 'assets/panduanbse/17.png',
      'description':
      'Sakit yang tidak dapat dijelaskan pada satu payudara.',
    },
    {
      'title': 'Tanda 5',
      'image': 'assets/panduanbse/18.png',
      'description':
      'Sakit yang tidak dapat dijelaskan pada satu payudara.',
    },
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheImages();
  }

  void _precacheImages() {
    final images = steps.map((step) => step['image']!).toList();
    ImagePrecacher.precacheMultiple(context, images);
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
    final images = steps.map((step) => step['image']!).toList();
    ImagePrecacher.precacheForPageView(context, images, index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Move to next page if not the last page; otherwise pop the screen
  void _handleContinue() {
    if (_currentPage < steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pop(context); // On last step, go back
    }
  }

  /// Optional "INFO" button example
  void _handleInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Info"),
        content: const Text(
            "Maklumat tambahan mengenai tanda-tanda bahaya.\n"
                "Anda boleh merujuk doktor sekiranya anda mengesan mana-mana tanda ini."
        ),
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
                      "Tanda - Tanda Bahaya",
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
