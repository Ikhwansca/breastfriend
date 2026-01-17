import 'package:flutter/material.dart';

/// A stateful dialog widget that shows a carousel of images.
class ImageCarouselDialog extends StatefulWidget {
  /// List of image asset paths to display in the carousel.
  final List<String> images;

  /// If true, show a "Go to Reminder" (or custom label) button on the last image.
  final bool showCalendarButton;

  /// Callback invoked when the user taps the button on the last image.
  final VoidCallback? onCalendarButtonPressed;

  /// Background color behind images (visible with BoxFit.contain).
  /// Defaults to [Color(0xFF910D51)] if not provided.
  final Color backgroundColor;

  /// **New:** Custom label for the button on the last image.
  /// Defaults to "Go to Reminder" if not specified.
  final String buttonLabel;

  const ImageCarouselDialog({
    Key? key,
    required this.images,
    this.showCalendarButton = false,
    this.onCalendarButtonPressed,
    this.backgroundColor = const Color(0xFF910D51),
    this.buttonLabel = 'Go to Reminder', // Default label
  }) : super(key: key);

  @override
  State<ImageCarouselDialog> createState() => ImageCarouselDialogState();
}

class ImageCarouselDialogState extends State<ImageCarouselDialog> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Initialize the PageController to manage swiping between images
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        // Close when tapping outside the card
        onTap: () => Navigator.of(context).pop(),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Dark semi-transparent background
            Container(
              color: const Color(0x80000000), // 50% black opacity
            ),
          // The main card in the center
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                height: MediaQuery.of(context).size.height * 0.7,
                // Use the user-defined background color
                color: widget.backgroundColor,
                child: Stack(
                  children: [
                    // PageView for swiping through images
                    PageView.builder(
                      controller: _pageController,
                      itemCount: widget.images.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        // Check if this is the last image
                        final bool isLast = index == widget.images.length - 1;

                        // The base Image widget
                        final imageWidget = Image.asset(
                          widget.images[index],
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            // If image fails to load
                            return Container(
                              color: widget.backgroundColor,
                              alignment: Alignment.center,
                              child: const Text('Error loading image'),
                            );
                          },
                        );

                        // If it's the last image AND showCalendarButton is true,
                        // we overlay a button at the bottom
                        if (isLast && widget.showCalendarButton) {
                          return Stack(
                            children: [
                              // Show the image
                              imageWidget,
                              // Overlay the button
                              Positioned(
                                // Increase bottom to move the button higher
                                bottom: 60,
                                // Use left & right for horizontal padding
                                left: 16,
                                right: 16,
                                child: ElevatedButton(
                                  onPressed: () {
                                    // Close the dialog
                                    Navigator.of(context).pop();
                                    // Fire the callback if provided
                                    if (widget.onCalendarButtonPressed != null) {
                                      widget.onCalendarButtonPressed!();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.pink,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 16,  // Slightly taller
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                  // Use the custom button label
                                  child: Text(
                                    widget.buttonLabel,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        } else {
                          // Normal image if not the last or button not requested
                          return imageWidget;
                        }
                      },
                    ),

                    // Dots indicator at the bottom
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(widget.images.length, (i) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: i == _currentIndex ? 12 : 8,
                            height: i == _currentIndex ? 12 : 8,
                            decoration: BoxDecoration(
                              color: i == _currentIndex ? Colors.blue : Colors.grey,
                              shape: BoxShape.circle,
                            ),
                          );
                        }),
                      ),
                    ),

                    // Close button (X) at the top-right
                    Positioned(
                      top: 16,
                      right: 16,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}
