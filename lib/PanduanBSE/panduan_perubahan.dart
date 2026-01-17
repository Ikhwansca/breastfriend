import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/utils/skeleton_loading.dart';

class BSEPerubahanPage extends StatefulWidget {
  const BSEPerubahanPage({Key? key}) : super(key: key);

  @override
  _BSEPerubahanPageState createState() => _BSEPerubahanPageState();
}

class _BSEPerubahanPageState extends State<BSEPerubahanPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // List of steps. Update or add image paths if you have specific assets,
  // or remove the 'image' field if you don't need images at all.
  final List<Map<String, String>> steps = [
    {
      'title': 'Ketulan Keras',
      'image': 'assets/panduanbse/8.png', // <-- Replace with your asset or remove if not needed
      'description':
      "Ketulan yang mencurigakan mungkin terasa:\n"
          "• Keras, tidak teratur, dan mungkin tidak bergerak.\n",
    },
    {
      'title': 'Kulit Menebal',
      'image': 'assets/panduanbse/9.png', // <-- Example placeholder image
      'description':
      "• Kulit terasa kasar, tegap dan berbenjol.\n"
          "• Tekstur kulit seperti kulit oren.\n"
          "• Kulit kelihatan merah, meradang atau berubah warna.\n",
    },
    {
      'title': 'Lekukan',
      'image': 'assets/panduanbse/10.png', // <-- Replace or remove
      'description':
      "Depresi atau 'lekukan' yang kelihatan atau boleh dirasai pada permukaan payudara.\n\n"
          "• Periksa lokasi dan saiz.\n"
          "• Tekstur (licin atau menebal).\n"
          "• Mobiliti.\n"
          "• Simetri.\n",
    },
    {
      'title': 'Perubahan Puting',
      'image': 'assets/panduanbse/11.png', // <-- Replace or remove
      'description':
      "Puting adalah tanda penting; perubahan padanya boleh menandakan pelbagai keadaan. Periksa:\n\n"
          "• Perubahan Penampilan\n"
          "• Asimetri\n"
          "• Kemerahan atau ruam\n"
          "• Cecair keluar dari puting\n"
          "• Penebalan di bawah puting\n"
          "• Sakit atau kelembutan berterusan\n",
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

  void _handleContinue() {
    if (_currentPage < steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pop(context); // If on last step, pop back
    }
  }

  void _handleInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Info"),
        content: const Text("Maklumat tambahan mengenai perubahan payudara."),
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
                      "PERUBAHAN ANATOMI",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.sanchez(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // PageView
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

                    const SizedBox(height: 20),

                    // Dot Indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(steps.length, (index) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _currentPage == index
                                ? Colors.pinkAccent
                                : Colors.grey,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 30),

                    // Buttons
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

              // Back button (top-left)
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
