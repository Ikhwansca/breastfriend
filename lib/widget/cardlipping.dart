import 'package:flutter/material.dart';
import 'dart:math';

class FlippingCard extends StatefulWidget {
  final String frontImagePath; // Front side image path
  final List<String> backImagePaths; // List of back side image paths
  final VoidCallback onClose;

  const FlippingCard({
    Key? key,
    required this.frontImagePath,
    required this.backImagePaths,
    required this.onClose,
  }) : super(key: key);

  @override
  FlippingCardState createState() => FlippingCardState();
}

class FlippingCardState extends State<FlippingCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flipAnimation;
  bool isFront = true;

  // Page Controller for swiping through back images
  final PageController _pageController = PageController();
  int _currentPageIndex = 0; // Current index of the PageView

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _flipAnimation = Tween<double>(begin: 0, end: pi).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  // Flip the card method
  void flipCard() {
    if (isFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    setState(() {
      isFront = !isFront;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double cardWidth = MediaQuery.of(context).size.width * 0.9;
    final double cardHeight = MediaQuery.of(context).size.height * 0.6;

    return GestureDetector(
      onTap: widget.onClose, // Close card when tapping outside
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Flipping card in the center
            GestureDetector(
              onTap: () {}, // Prevent closing when tapping on the card itself
              child: AnimatedBuilder(
                animation: _flipAnimation,
                builder: (context, child) {
                  final isFlipped = _flipAnimation.value >= (pi / 2);
                  return Stack(
                    alignment: Alignment.topRight,
                    children: [
                      Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.rotationY(_flipAnimation.value),
                        child: isFlipped
                            ? Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.rotationY(pi),
                          child: _buildBackSide(cardWidth, cardHeight),
                        )
                            : _buildImageCard(widget.frontImagePath, cardWidth, cardHeight),
                      ),
                      // Close button on the top-right of the card
                      Positioned(
                        right: 8,
                        top: 8,
                        child: GestureDetector(
                          onTap: widget.onClose,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black54,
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build front image card
  Widget _buildImageCard(String imagePath, double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 12,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  // Build back side with swipeable images and navigation dots
  Widget _buildBackSide(double width, double height) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: width,
          height: height,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPageIndex = index;
              });
            },
            itemCount: widget.backImagePaths.length,
            itemBuilder: (context, index) {
              return _buildImageCard(widget.backImagePaths[index], width, height);
            },
          ),
        ),
        // Navigation dots stacked on the card
        Positioned(
          bottom: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.backImagePaths.length, (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentPageIndex == index ? 12 : 8,
                height: _currentPageIndex == index ? 12 : 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentPageIndex == index ? Colors.pinkAccent : Colors.grey,
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }
}
