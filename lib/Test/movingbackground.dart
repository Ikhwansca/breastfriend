import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/services.dart'; // For loading assets
import 'dart:typed_data'; // For byte data
import 'dart:async'; // For Completer

class MovingBackground extends StatefulWidget {
  final ScrollController scrollController;

  const MovingBackground({Key? key, required this.scrollController}) : super(key: key);

  @override
  _MovingBackgroundState createState() => _MovingBackgroundState();
}


class _MovingBackgroundState extends State<MovingBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final ScrollController _scrollController = ScrollController();
  double fillPercentage = 0.55; // Initially 40% full
  List<ui.Image> images = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    // Use the passed scroll controller instead of creating a new one
    widget.scrollController.addListener(() {
      setState(() {
        fillPercentage = (0.55 + (widget.scrollController.offset / 1200)).clamp(0.4, 1.0);
      });
    });

    _loadImages();
  }


  Future<void> _loadImages() async {
    const String imagePath = 'assets/icon/bseicon.png';
    for (int i = 0; i < 7; i++) {
      final ui.Image image = await _loadAssetImage(imagePath);
      images.add(image);
    }
    setState(() {});
  }

  Future<ui.Image> _loadAssetImage(String assetPath) async {
    final ByteData data = await rootBundle.load(assetPath);
    final Uint8List list = data.buffer.asUint8List();
    final Completer<ui.Image> completer = Completer();
    ui.decodeImageFromList(list, (ui.Image img) {
      completer.complete(img);
    });
    return completer.future;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: images.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Stack(
        children: [
          // Background with dynamic filling
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return CustomPaint(
                size: MediaQuery.of(context).size,
                painter: WavePainter(
                  animationValue: _animationController.value,
                  fillPercentage: fillPercentage,
                  images: images,
                ),
              );
            },
          ),

          // Foreground scrollable content
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                const SizedBox(height: 1200), // Add content to enable scrolling
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WavePainter extends CustomPainter {
  final double animationValue;
  final double fillPercentage;
  final List<ui.Image> images;

  WavePainter({
    required this.animationValue,
    required this.fillPercentage,
    required this.images,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double waterLevel = size.height * (1 - fillPercentage);

    final Paint wavePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFDEDE5), Color(0xFFFFF3F3)], // Match the UI color scheme
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, waterLevel, size.width, size.height - waterLevel));

    final Path wavePath = Path();
    double amplitude = 30; // Wave height
    double frequency = 3;  // Number of waves
    double phaseShift = animationValue * 2 * math.pi;

    for (double i = 0; i <= size.width; i++) {
      double y = math.sin((i / size.width * frequency * math.pi) + phaseShift) * amplitude + waterLevel;
      wavePath.lineTo(i, y);
    }

    wavePath.lineTo(size.width, size.height);
    wavePath.lineTo(0, size.height);
    wavePath.close();

    canvas.drawPath(wavePath, wavePaint);

    // Image scale factor (1/10th of original size)
    const double scaleFactor = 0.1;

    List<Offset> positions = [
      Offset(size.width * 0.10, waterLevel + (animationValue * 80)),
      Offset(size.width * 0.75, waterLevel + (animationValue * 40)),
      Offset(size.width * 0.30, waterLevel + (animationValue * 100)),
      Offset(size.width * 0.55, waterLevel + (animationValue * 150)),
      Offset(size.width * 0.15, waterLevel + (animationValue * 200)),
      Offset(size.width * 0.70, waterLevel + (animationValue * 50)),
      Offset(size.width * 0.50, waterLevel + (animationValue * 120)),
    ];

    for (int i = 0; i < images.length; i++) {
      canvas.drawImageRect(
        images[i],
        Rect.fromLTWH(0, 0, images[i].width.toDouble(), images[i].height.toDouble()),
        Rect.fromLTWH(
          positions[i].dx, // X position
          positions[i].dy, // Y position
          images[i].width.toDouble() * scaleFactor,
          images[i].height.toDouble() * scaleFactor,
        ),
        Paint(),
      );
    }
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.fillPercentage != fillPercentage;
  }
}