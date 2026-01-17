import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import 'package:breastfriend/Guidebook/saringandata.dart';

class SaringaPage extends StatefulWidget {
  const SaringaPage({Key? key}) : super(key: key);

  @override
  _SaringaPageState createState() => _SaringaPageState();
}

class _SaringaPageState extends State<SaringaPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  void _initializeVideo() {
    if (saringaMediaList[5].endsWith('.mp4')) {
      _videoController = VideoPlayerController.asset(saringaMediaList[5])
        ..initialize().then((_) {
          setState(() {});
          _videoController?.setLooping(true);
        }).catchError((error) {
          debugPrint("Error loading video: $error");
        });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Widget _buildMedia(int index) {
    if (index == 5) {
      // Show video on slide 6
      return _videoController != null && _videoController!.value.isInitialized
          ? AspectRatio(
        aspectRatio: _videoController!.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_videoController!),
            IconButton(
              icon: Icon(
                _videoController!.value.isPlaying
                    ? Icons.pause
                    : Icons.play_arrow,
                color: Colors.white,
                size: 50,
              ),
              onPressed: () {
                setState(() {
                  if (_videoController!.value.isPlaying) {
                    _videoController?.pause();
                  } else {
                    _videoController?.play();
                  }
                });
              },
            ),
          ],
        ),
      )
          : const Center(child: CircularProgressIndicator());
    } else {
      // Show images for other slides
      return Image.asset(
        saringaMediaList[index],
        fit: BoxFit.contain,
        width: MediaQuery.of(context).size.width * 0.95,
        height: MediaQuery.of(context).size.height * 0.95,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    color: Colors.black,
                    size: 20), // Adjusted icon size
                const SizedBox(width: 2), // Reduced spacing
                Flexible(
                  child: Text('Back',
                      overflow: TextOverflow.ellipsis, // Handle text overflow
                      style: GoogleFonts.sanchez(
                        color: Colors.black,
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
            itemCount: saringaMediaList.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
                if (index == 5) {
                  _videoController?.play();
                } else {
                  _videoController?.pause();
                }
              });
            },
            itemBuilder: (context, index) {
              return Container(
                color: const Color(0xFFa4dff8),
                child: Center(child: _buildMedia(index)),
              );
            },
          ),

          // Progress bar
          Positioned(
            bottom: isPortrait ? 100 : 50,
            left: 20,
            right: 20,
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: (_currentIndex + 1) / saringaMediaList.length,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.pink),
                  minHeight: 8.0,
                ),
                const SizedBox(height: 10),
                Text(
                  '${_currentIndex + 1} / ${saringaMediaList.length}',
                  style: GoogleFonts.sanchez(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),

          // Continue button
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: () {
                if (_currentIndex == saringaMediaList.length - 1) {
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
                _currentIndex == saringaMediaList.length - 1 ? 'Selesai' : 'Teruskan',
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
