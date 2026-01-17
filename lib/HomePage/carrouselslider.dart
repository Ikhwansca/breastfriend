import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:breastfriend/utils/skeleton_loading.dart';

class CarouselWidget extends StatefulWidget {
  final Function(String, String) onCardTap;

  const CarouselWidget({Key? key, required this.onCardTap}) : super(key: key);

  @override
  State<CarouselWidget> createState() => _CarouselWidgetState();
}

class _CarouselWidgetState extends State<CarouselWidget> {
  final List<String> images = [
    'assets/mitos/1.png',
    'assets/mitos/2.png',
    'assets/mitos/3.png',
    'assets/mitos/4.png',
    'assets/mitos/5.png',
  ];

  bool _imagesLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheImages();
  }

  Future<void> _precacheImages() async {
    if (_imagesLoaded) return;

    // Precache first 3 images immediately for faster initial display
    await ImagePrecacher.precacheMultiple(
      context,
      images.take(3).toList(),
    );

    if (mounted) {
      setState(() {
        _imagesLoaded = true;
      });
    }

    // Precache remaining images in background
    if (images.length > 3 && mounted) {
      ImagePrecacher.precacheMultiple(
        context,
        images.skip(3).toList(),
      );
    }
  }

  void _onPageChanged(int index, CarouselPageChangedReason reason) {
    // Precache adjacent images
    ImagePrecacher.precacheForPageView(context, images, index);
  }

  @override
  Widget build(BuildContext context) {
    if (!_imagesLoaded) {
      return ShimmerEffect(
        child: Container(
          height: 450,
          margin: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      );
    }

    return CarouselSlider.builder(
      itemCount: images.length,
      options: CarouselOptions(
        height: 450,
        enlargeCenterPage: true,
        enlargeStrategy: CenterPageEnlargeStrategy.scale,
        enlargeFactor: 0.3,
        autoPlay: false,
        autoPlayInterval: const Duration(seconds: 3),
        viewportFraction: 0.95,
        aspectRatio: 16 / 9,
        onPageChanged: _onPageChanged,
      ),
      itemBuilder: (context, index, realIndex) {
        final imagePath = images[index];
        return GestureDetector(
          onTap: () => widget.onCardTap(
            "assets/homepage/mitos/1.png",
            "assets/homepage/mitos/2.png",
          ),
          child: Container(
            width: 400,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Colors.black,
                width: 1,
              ),
              image: DecorationImage(
                image: AssetImage(imagePath),
                fit: BoxFit.cover,
              ),
            ),
          ),
        );
      },
    );
  }
}
