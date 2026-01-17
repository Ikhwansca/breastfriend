import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/utils/skeleton_loading.dart';

class BSEFizikalPage extends StatefulWidget {
  const BSEFizikalPage({Key? key}) : super(key: key);

  @override
  _BSEFizikalPageState createState() => _BSEFizikalPageState();
}

class _BSEFizikalPageState extends State<BSEFizikalPage> {
  // PageController to track which page (step) is currently visible
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // List of steps, each with an image, title, and description
  // Replace image paths with your actual image assets if needed
  final List<Map<String, String>> steps = [
    {
      'title': 'Langkah 1',
      'image': 'assets/panduanbse/4.png',
      'description': 'Lakukan pemeriksaan ketika berdiri atau baring.',
    },
    {
      'title': 'Langkah 2',
      'image': 'assets/panduanbse/5.png',
      'description':
      'Gunakan hujung jari untuk merasakan seluruh kawasan payudara '
          'sehingga puting, termasuk ketiak, dalam gerakan bulat.',
    },
    {
      'title': 'Langkah 3',
      'image': 'assets/panduanbse/6.png',
      'description':
      'Tekan dengan pelbagai tahap tekanan pada payudara anda '
          '(ringan, sederhana, kuat).',
    },
    {
      'title': 'Langkah 3',
      'image': 'assets/panduanbse/7.png',
      'description':
      'Tekan dengan pelbagai tahap tekanan pada payudara anda '
          '(ringan, sederhana, kuat).',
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
      Navigator.pop(context);
    }
  }

  /// Example action for "INFO" button: shows a dialog
  void _handleInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Info"),
        content: const Text("Maklumat tambahan mengenai langkah-langkah fizikal."),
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
        color: const Color(0xFFF7C3CC), // Pink background
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // Title at the top
                    Text(
                      "PEMERIKSAAN FIZIKAL",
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
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 16,
                        runSpacing: 10,
                        children: [
                          // CONTINUE button
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16), // left/right padding
                            child: SizedBox(
                              width: double.infinity, // make the button take the full available width
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: const BorderSide(color: Colors.black, width: 1),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                                onPressed: _handleContinue,
                                child: Text(
                                  _currentPage == steps.length - 1 ? "SELESAI" : "TERUSKAN",
                                  style: GoogleFonts.sanchez(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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
