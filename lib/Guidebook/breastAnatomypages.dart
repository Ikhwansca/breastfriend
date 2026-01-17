import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'breast_anatomy_data.dart';

class BreastAnatomyPage extends StatefulWidget {
  const BreastAnatomyPage({Key? key}) : super(key: key);

  @override
  _BreastAnatomyPageState createState() => _BreastAnatomyPageState();
}

class _BreastAnatomyPageState extends State<BreastAnatomyPage> {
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
                    color: Colors.white,
                    size: 20), // Adjusted icon size
                const SizedBox(width: 2), // Reduced spacing
                Flexible(
                  child: Text('Back',
                      overflow: TextOverflow.ellipsis, // Handle text overflow
                      style: GoogleFonts.sanchez(
                        color: Colors.white,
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
            itemCount: anatomyImageList.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Container(
                width: screenWidth,
                height: screenHeight,
                color: const Color(0xFF5D0909),  // Background color
                child: Stack(
                  children: [
                    Center(
                      child: Image.asset(
                        anatomyImageList[index],
                        fit: BoxFit.contain,
                        width: screenWidth * 0.95,
                        height: screenHeight * 0.95,
                      ),
                    ),
                    if (anatomyMarkers.containsKey(index))
                      _buildInteractiveMarkers(context, anatomyMarkers[index]!),
                  ],
                ),
              );
            },
          ),

          // Dots indicator at the bottom
          Positioned(
            bottom: isPortrait ? 90 : 50,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(anatomyImageList.length, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5.0),
                  width: _currentIndex == index ? 12.0 : 8.0,
                  height: _currentIndex == index ? 12.0 : 8.0,
                  decoration: BoxDecoration(
                    color: _currentIndex == index ? Colors.pink : Colors.grey,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                );
              }),
            ),
          ),

          // Continue button at the bottom
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: () {
                if (_currentIndex == anatomyImageList.length - 1) {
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
                _currentIndex == anatomyImageList.length - 1 ? 'Tamat' : 'Teruskan',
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

  // Function to build interactive markers for slides with annotations
  // Function to build interactive markers for slides with annotations
  Widget _buildInteractiveMarkers(BuildContext context, List<BreastMarker> markers) {
    return Stack(
      children: markers.map((marker) {
        return Align(
          alignment: marker.position,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Container with a semi-transparent background for the title
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),   // Black, semi-transparent
                  borderRadius: BorderRadius.circular(12),// Rounded corners
                  border: Border.all(color: Colors.white, width: 1), // White border
                ),
                child: Text(
                  marker.title,
                  style: GoogleFonts.sanchez(
                    color: Colors.white,     // White text
                    fontSize: 14,           // Adjust as needed
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 4), // Space between title container and marker

              // The marker icon (red circle)
              GestureDetector(
                onTap: () => _showInfoDialog(context, marker),
                child: Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Center(
                    child: Icon(Icons.add, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Function to show an information dialog when marker is tapped
  void _showInfoDialog(BuildContext context, BreastMarker marker) {
    final bool isSlide3 = (_currentIndex == 3); // or _currentIndex == 3 if desired
    final bool hasImage = (marker.imageAsset != null && marker.imageAsset!.isNotEmpty);

    debugPrint('=== _showInfoDialog called ===');
    debugPrint('Current slide index: $_currentIndex');
    debugPrint('isSlide3 = $isSlide3');
    debugPrint('marker.title = ${marker.title}');
    debugPrint('marker.description = ${marker.description}');
    debugPrint('marker.imageAsset = ${marker.imageAsset}');
    debugPrint('hasImage = $hasImage');

    if (isSlide3 && hasImage) {
      // Show constrained dialog with image
      debugPrint('Showing image-based card dialog with height constraint.');
      showDialog(
        context: context,
        builder: (context) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              // Constrain max height to 80% of the screen height
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              child: SingleChildScrollView(
                child: Center(
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // The image at the top
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                          child: Image.asset(
                            marker.imageAsset!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              debugPrint('Error loading image: $error');
                              return Container(
                                color: Colors.grey[300],
                                height: 150,
                                alignment: Alignment.center,
                                child: const Text('Error loading image'),
                              );
                            },
                          ),
                        ),

                        // marker info
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            children: [
                              Text(
                                marker.title,
                                style: GoogleFonts.sanchez(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                marker.description,
                                style: GoogleFonts.sanchez(fontSize: 16),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

                        // Close button
                        Align(
                          alignment: Alignment.bottomRight,
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    } else {
      // Fallback: usual AlertDialog
      debugPrint('Showing fallback dialog.');
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              marker.title,
              style: GoogleFonts.sanchez(fontWeight: FontWeight.bold),
            ),
            content: Text(
              marker.description,
              style: GoogleFonts.sanchez(fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    }
  }

}
