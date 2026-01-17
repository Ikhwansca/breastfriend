import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'dart:math';
import 'package:breastfriend/aktiviti/matchingmemorylist.dart';
import 'package:breastfriend/aktiviti/questiondialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:breastfriend/aktiviti/transition.dart';
import 'package:breastfriend/utils/skeleton_loading.dart';

class MatchingMemoryGamePage extends StatefulWidget {
  final int level; // Pass the level dynamically (1,2,3,...)

  const MatchingMemoryGamePage({Key? key, required this.level}) : super(key: key);

  @override
  _MatchingMemoryGamePageState createState() => _MatchingMemoryGamePageState();
}

class _MatchingMemoryGamePageState extends State<MatchingMemoryGamePage>
    with SingleTickerProviderStateMixin {
  final backgroundColor = const Color(0xFF5D4A4F);

  List<CardItem> _cards = [];
  List<bool> _flipped = [];
  List<bool> _matched = [];
  bool _isCarouselView = false;


  String _levelText = ""; // store level text after _initializeGame()
  Timer? _starTimer;
  bool _isLoading = true;  // Add loading state

  int? _firstCardIndex;
  int _matchedPairs = 0;
  int _score = 0;
  int _timeElapsed = 0; // Timer in seconds

  late AnimationController _controller;
  late Animation<double> _shuffleAnimation;

  List<AnimationController> _cardControllers = [];
  List<Animation<double>> _cardAnimations = [];

  List<String> _originalOrder = [];
  List<String> _finalOrder = [];
  List<Offset> _cardOffsets = [];

  bool _showStar = false;
  double _starTop = 300;

  // Layout variables will be computed dynamically
  double _cardWidth = 100;
  double _cardHeight = 150;
  double _horizontalSpacing = 8;
  double _verticalSpacing = 8;
  double _padding = 16;
  int _columns = 2;
  int _rows = 2; // default, will adjust based on level

  Timer? _gameTimer;


  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _shuffleAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _precacheGameImages();
      _initializeGame();
    });
  }

  void _precacheGameImages() {
    // Precache card back image
    ImagePrecacher.precache(context, 'assets/Logo/Cherit_noback.png');

    // Precache all card images from the card pairs
    final imageCards = cardPairs.where((card) => card.isImage).toList();
    final imagePaths = imageCards.map((card) => card.content).toList();
    ImagePrecacher.precacheMultiple(context, imagePaths);
  }

  void _initializeGame() {
    setState(() => _isLoading = true);

    // Create pairs list while maintaining question-answer relationships
    List<List<CardItem>> allPairs = [];
    for (int i = 0; i < cardPairs.length; i += 2) {
      if (i + 1 < cardPairs.length) {
        allPairs.add([cardPairs[i], cardPairs[i + 1]]);
      }
    }

    // Shuffle the pairs
    allPairs.shuffle();

    // Determine number of pairs based on level
    int numberOfPairs;
    switch (widget.level) {
      case 1:
        numberOfPairs = 4;
        break;
      case 2:
        numberOfPairs = 8;
        break;
      case 3:
        numberOfPairs = 12;
        break;
      default:
        numberOfPairs = allPairs.length;
    }

    // Take the required number of pairs and flatten them
    List<CardItem> selectedCards = [];
    for (int i = 0; i < min(numberOfPairs, allPairs.length); i++) {
      selectedCards.addAll(allPairs[i]);
    }

    // Ensure even number of cards
    if (selectedCards.length % 2 != 0 && selectedCards.isNotEmpty) {
      selectedCards.removeLast();
    }

    _cards = selectedCards;
    _flipped = List<bool>.filled(_cards.length, true);
    _matched = List<bool>.filled(_cards.length, false);
    _matchedPairs = 0;
    _score = 0;
    _timeElapsed = 0;

    _gameTimer?.cancel();

    Future.delayed(const Duration(seconds: 3), () {
      setState(() {
        _flipped = List<bool>.filled(_cards.length, false);
        _shuffleCards();
        _isLoading = false;

        _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            _timeElapsed++;
          });
        });
      });
    });
  }

  void _toggleLayout() {
    setState(() {
      _isCarouselView = !_isCarouselView;
    });
  }





  void _shuffleCards() {
    setState(() {
      _cards.shuffle(Random());
    });
  }


  Widget _buildGridView() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: _cards.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 100 / 150,
      ),
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () => _onCardTapped(index),
          child: _buildCard(index),
        );
      },
    );
  }
  Widget _buildCarouselView() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.4,  // Keep original height
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.8),
        itemCount: _cards.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              _onCardTapped(index);
            },
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final double rotationValue = _flipped[index] || _matched[index] ? pi : _controller.value * pi;
                return Transform(
                  transform: Matrix4.rotationY(rotationValue),
                  alignment: Alignment.center,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: _flipped[index] || _matched[index] ? Colors.white : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 4,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Center(
                        child: rotationValue >= (pi / 2)
                            ? Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.rotationY(pi),
                          child: _cards[index].isImage
                              ? Image.asset(
                            _cards[index].content,
                            fit: BoxFit.contain,
                          )
                              : Text(
                            _cards[index].content,
                            style: GoogleFonts.sanchez(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        )
                            : Image.asset(
                          'assets/Logo/Cherit_noback.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }






  void _performRandomSwaps(List<String> list, int swapsCount) {
    final rand = Random();
    for (int i = 0; i < swapsCount; i++) {
      int index1 = rand.nextInt(list.length);
      int index2 = rand.nextInt(list.length);
      if (index1 != index2) {
        String temp = list[index1];
        list[index1] = list[index2];
        list[index2] = temp;
      }
    }
  }

  Offset _cardPosition(int index) {
    int col = index % _columns;
    int row = index ~/ _columns;

    double x = _padding + col * (_cardWidth + _horizontalSpacing);
    double y = _padding + row * (_cardHeight + _verticalSpacing);

    return Offset(x, y);
  }

  int _countOpenCards() {
    int count = 0;
    for (int i = 0; i < _flipped.length; i++) {
      if (_flipped[i] == true && _matched[i] == false) {
        count++;
      }
    }
    return count;
  }

  void _onCardTapped(int index) {
    if (_matched[index]) return; // Ignore if the card is already matched

    if (_flipped[index]) {
      // If card is already flipped, show it in a dialog
      CardItem card = _cards[index];
      _showLargeCard(
        card.content,
        isImage: card.isImage, // Pass whether it's an image or not
      );
      return;
    }

    if (_countOpenCards() >= 2) return;

    setState(() {
      _flipped[index] = true;

      if (_firstCardIndex == null) {
        _firstCardIndex = index;
      } else {
        CardItem firstCard = _cards[_firstCardIndex!];
        CardItem secondCard = _cards[index];

        bool isMatchingPair = false;

        if (firstCard.isQuestion) {
          if (firstCard.answerText != null && secondCard.content == firstCard.answerText) {
            isMatchingPair = true;
          } else if (firstCard.answerImage != null && secondCard.answerImage == firstCard.answerImage) {
            isMatchingPair = true;
          }
        } else if (secondCard.isQuestion) {
          if (secondCard.answerText != null && firstCard.content == secondCard.answerText) {
            isMatchingPair = true;
          } else if (secondCard.answerImage != null && firstCard.answerImage == secondCard.answerImage) {
            isMatchingPair = true;
          }
        }

        if (isMatchingPair) {
          _matched[_firstCardIndex!] = true;
          _matched[index] = true;
          _matchedPairs++;
          _score += 10;
        } else {
          _score -= 2;
          int firstCardIndex = _firstCardIndex!;
          Timer(const Duration(seconds: 1), () {
            setState(() {
              _flipped[firstCardIndex] = false;
              _flipped[index] = false;
            });
          });
        }
        _firstCardIndex = null;
      }
    });

    if (_matchedPairs == _cards.length ~/ 2) {
      _showGameCompletionDialog();
    }
  }



  void _showLargeCard(String content, {bool isImage = false}) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.transparent,
          contentPadding: EdgeInsets.zero,
          content: Stack(
            children: [
              Center(
                child: Container(
                  width: isImage ? 300 : 300,
                  height: isImage ? 300 : 450,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(4, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: isImage
                        ? Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Image.asset(
                        content,
                        fit: BoxFit.contain,
                      ),
                    )
                        : Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        content,
                        style: GoogleFonts.sanchez(
                          fontSize: 80,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: CircleAvatar(
                    backgroundColor: Colors.black87,
                    radius: 16,
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }


  void _showGameCompletionDialog() async {
    _gameTimer?.cancel();

    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }

    Map<String, dynamic> gameResult = {
      'game_name': 'Memory Matching Game',
      'level': widget.level,
      'score': _score,
      'time': _timeElapsed,
      'status': _isOnline() ? 'online' : 'offline',
      'timestamp': FieldValue.serverTimestamp(),
    };

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('Game_result')
          .add(gameResult);

      print('Game results saved successfully');
    } catch (e) {
      print('Error saving game results: $e');
    }

    Future.delayed(const Duration(milliseconds: 500), () {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16), // Rounded corners
            ),
            title: Text(
              'Tahniah!',
              style: GoogleFonts.sanchez(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            content: Text(
              'Anda telah berjaya memadankan semua kad!',
              style: GoogleFonts.sanchez(
                fontSize: 16,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            actionsPadding: const EdgeInsets.symmetric(horizontal: 24),
            actions: [
              SizedBox(
                width: double.infinity, // Make button full width
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _initializeGame();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent, // Button color
                    foregroundColor: Colors.white, // Text color
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12), // Rounded corners
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    'Main Semula',
                    style: GoogleFonts.sanchez(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity, // Make button full width
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context); // Navigate back to previous screen
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey, // Button color
                    foregroundColor: Colors.white, // Text color
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12), // Rounded corners
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    'Kembali',
                    style: GoogleFonts.sanchez(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      );
    });
  }


// Function to check online or offline status
  bool _isOnline() {
    // You can implement actual connectivity check using the connectivity_plus package
    // For now, returning true for demonstration purposes
    return true;
  }


  void _showFloatingStar() {
    setState(() {
      _showStar = true;
      _starTop = 300;
    });

    Timer(const Duration(milliseconds: 50), () {
      setState(() {
        _starTop = 200;
      });
    });

    _starTimer = Timer(const Duration(seconds: 1), () {
      setState(() {
        _showStar = false;
      });
    });
  }



  @override
  void dispose() {
    _controller.dispose();
    _gameTimer?.cancel();  // Cancel the timer properly
    _starTimer?.cancel();
    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    int pairsLeft = (_cards.isNotEmpty ? (_cards.length ~/ 2) - _matchedPairs : 0);

    // Show skeleton loading if the game is still initializing
    if (_cards.isEmpty) {
      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            TextButton.icon(
              onPressed: _toggleLayout,
              icon: const Icon(Icons.view_carousel, color: Colors.white),
              label: Text(
                'Change Layout',
                style: GoogleFonts.sanchez(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ShimmerEffect(
            baseColor: Colors.grey[700]!,
            highlightColor: Colors.grey[500]!,
            child: Column(
              children: [
                // Title skeleton
                Container(
                  width: 200,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 16),
                // Info box skeleton
                Container(
                  width: double.infinity,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 32),
                // Grid skeleton
                Expanded(
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 8,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 100 / 150,
                    ),
                    itemBuilder: (context, index) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[600],
                          borderRadius: BorderRadius.circular(12),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: _toggleLayout,
            icon: Icon(Icons.view_carousel, color: Colors.white),
            label: Text(
              'Change Layout',
              style: GoogleFonts.sanchez(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                _levelText,
                style: GoogleFonts.sanchez(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,  // Bright background
                  borderRadius: BorderRadius.circular(12),  // Rounded corners
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(4, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Padankan semua kad dengan tepat untuk menang!',
                      style: GoogleFonts.sanchez(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,  // Readable color
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Score: $_score',
                          style: GoogleFonts.sanchez(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'Time: $_timeElapsed s',
                          style: GoogleFonts.sanchez(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              AnimatedBuilder(
                animation: _shuffleAnimation,
                builder: (context, child) {
                  return _isCarouselView ? _buildCarouselView() : _buildGridView();
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    showQuestionAnswerDialog(context, _cards, _flipped, _matched);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    "Senarai Soalan",
                    style: GoogleFonts.sanchez(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    "Kembali",
                    style: GoogleFonts.sanchez(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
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





  Widget _buildCard(int index) {
    bool isFlipped = _flipped[index] || _matched[index];
    CardItem card = _cards[index];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      transform: Matrix4.rotationY(isFlipped ? 0 : pi),
      transformAlignment: Alignment.center,
      decoration: BoxDecoration(
        color: isFlipped ? Colors.white : Colors.grey[300],
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(2, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: isFlipped
            ? (card.isImage
            ? Image.asset(
          card.content, // Image path if it's an image card
          fit: BoxFit.contain,
          width: 60,
          height: 60,
        )
            : Text(
          card.content, // Text if it's a text card
          style: GoogleFonts.sanchez(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ))
            : Image.asset(
          'assets/Logo/Cherit_noback.png', // Backside of the card
          fit: BoxFit.contain,
          width: 60,
          height: 60,
        ),
      ),
    );
  }

}
