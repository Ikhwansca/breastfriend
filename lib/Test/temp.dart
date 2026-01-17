import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'dart:math';

class MatchingMemoryGamePage extends StatefulWidget {
  final int level; // Pass the level dynamically (1,2,3,...)

  const MatchingMemoryGamePage({Key? key, required this.level}) : super(key: key);

  @override
  _MatchingMemoryGamePageState createState() => _MatchingMemoryGamePageState();
}

class _MatchingMemoryGamePageState extends State<MatchingMemoryGamePage>
    with SingleTickerProviderStateMixin {
  final backgroundColor = const Color(0xFF5D4A4F);

  late List<String> _cards;
  late List<bool> _flipped;
  late List<bool> _matched;

  int? _firstCardIndex;
  int _matchedPairs = 0;
  int _score = 0;
  int _timeElapsed = 0; // Timer in seconds

  late AnimationController _controller;
  late Animation<double> _shuffleAnimation;

  late List<String> _originalOrder;
  late List<String> _finalOrder;
  List<Offset> _cardOffsets = [];

  bool _showStar = false;
  double _starTop = 300;
  late Timer _starTimer;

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
      _initializeGame();
    });
  }

  void _initializeGame() {
    // Determine number of pairs and grid based on level
    int pairs;
    String levelText;

    // For example:
    // Level 1: 2 pairs (4 cards) in a 2x2 grid
    // Level 2: 6 pairs (12 cards) in a 3x4 grid
    // Level 3: 8 pairs (16 cards) in a 4x4 grid
    // You can add more logic for higher levels as needed.

    switch (widget.level) {
      case 1:
        pairs = 4;
        _columns = 2;
        _rows = 4;
        levelText = "TAHAP 1 : MUDAH";
        break;
      case 2:
        pairs = 6;
        _columns = 3;
        _rows = 4;
        levelText = "TAHAP 2 : SEDERHANA";
        break;
      case 3:
        pairs = 8;
        _columns = 4;
        _rows = 4;
        levelText = "TAHAP 3 : SUSAH";
        break;
      default:
      // For any other level, just default to level 1 settings or handle differently
        pairs = 2;
        _columns = 2;
        _rows = 2;
        levelText = "TAHAP 1 : MUDAH";
        break;
    }

    // Generate card letters
    // For example, use letters from A onwards
    // If pairs=8, we use A,B,C,D,E,F,G,H
    List<String> letters = [];
    for (int i = 0; i < pairs; i++) {
      letters.add(String.fromCharCode('A'.codeUnitAt(0) + i));
    }

    _cards = [...letters, ...letters];
    _cards.shuffle(Random());
    _originalOrder = List.from(_cards);

    _flipped = List<bool>.filled(_cards.length, true); // start face-up
    _matched = List<bool>.filled(_cards.length, false);
    _matchedPairs = 0;
    _score = 0;
    _timeElapsed = 0;

    // Start timer
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _timeElapsed++;
      });
    });

    setState(() {
      _firstCardIndex = null;
    });

    // After preview (2s), flip down and perform random swaps
    Timer(const Duration(seconds: 2), () {
      setState(() {
        _flipped = List<bool>.filled(_cards.length, false);
      });

      _finalOrder = List.from(_originalOrder);
      _performRandomSwaps(_finalOrder, 5); // Perform random swaps

      // Compute positional offsets for the shuffle animation
      _cardOffsets = [];
      for (int i = 0; i < _originalOrder.length; i++) {
        String card = _originalOrder[i];
        int finalIndex = _finalOrder.indexOf(card);

        Offset originalPos = _cardPosition(i);
        Offset finalPos = _cardPosition(finalIndex);

        Offset diff = originalPos - finalPos;
        _cardOffsets.add(diff);
      }

      _controller.forward(from: 0).then((_) {
        setState(() {
          _cards = List.from(_finalOrder);
        });
      });
    });

    // Store the level text in state so we can access in build
    _levelText = levelText;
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
    // If the card is already open or matched, show the larger version
    if (_flipped[index] || _matched[index]) {
      _showLargeCard(_cards[index]);
      return;
    }

    // If 2 are already open, ignore tap
    if (_countOpenCards() >= 2) {
      return;
    }

    setState(() {
      _flipped[index] = true;

      if (_firstCardIndex == null) {
        _firstCardIndex = index;
      } else {
        if (_cards[_firstCardIndex!] == _cards[index]) {
          // Match found
          _matched[_firstCardIndex!] = true;
          _matched[index] = true;
          _matchedPairs++;

          _score += 10;
          _showFloatingStar();
        } else {
          // Mismatch
          _score -= 2;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Kad tidak sepadan! Cuba lagi."),
              duration: Duration(seconds: 1),
              backgroundColor: Colors.redAccent,
            ),
          );
          int firstCard = _firstCardIndex!;
          Timer(const Duration(seconds: 1), () {
            setState(() {
              _flipped[firstCard] = false;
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

  void _showLargeCard(String card) {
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
                  width: 300,
                  height: 450,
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
                    child: Text(
                      card,
                      style: GoogleFonts.sanchez(
                        fontSize: 80,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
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

  void _showGameCompletionDialog() {
    _gameTimer?.cancel();
    Future.delayed(const Duration(milliseconds: 500), () {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            title: Text(
              'Tahniah!',
              style: GoogleFonts.sanchez(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.black87,
              ),
            ),
            content: Text(
              'Anda telah berjaya memadankan semua kad!',
              style: GoogleFonts.sanchez(
                fontSize: 16,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _initializeGame();
                },
                child: Text(
                  'Main Semula',
                  style: GoogleFonts.sanchez(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          );
        },
      );
    });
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

  String _levelText = ""; // store level text after _initializeGame()

  @override
  void dispose() {
    _controller.dispose();
    _gameTimer?.cancel();
    _starTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int pairsLeft = (_cards.length ~/ 2) - _matchedPairs;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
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
                  Text(
                    'Padankan semua kad dengan tepat untuk menang!',
                    style: GoogleFonts.sanchez(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Pairs left: $pairsLeft/${_cards.length ~/ 2}',
                        style: GoogleFonts.sanchez(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Score: $_score',
                        style: GoogleFonts.sanchez(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Time: $_timeElapsed s',
                        style: GoogleFonts.sanchez(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  AnimatedBuilder(
                    animation: _shuffleAnimation,
                    builder: (context, child) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: _cards.length,
                          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 100,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 100 / 150,
                          ),
                          itemBuilder: (context, index) {
                            final card = _cards[index];
                            final origIndex = _originalOrder.indexOf(card);

                            Offset offset = Offset.zero;
                            if (_cardOffsets.isNotEmpty &&
                                origIndex < _cardOffsets.length) {
                              offset = _cardOffsets[origIndex] *
                                  (1 - _shuffleAnimation.value);
                            }

                            return Transform.translate(
                              offset: offset,
                              child: GestureDetector(
                                onTap: () => _onCardTapped(index),
                                child: _buildCard(index),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          if (_showStar)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 500),
              left: MediaQuery.of(context).size.width / 2 - 24,
              top: _starTop,
              child: const Icon(
                Icons.star,
                color: Colors.yellowAccent,
                size: 48,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCard(int index) {
    // Determine if the card is flipped or matched
    bool isFlipped = _flipped[index] || _matched[index];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      transform: Matrix4.rotationY(isFlipped ? 0 : pi),
      transformAlignment: Alignment.center,
      decoration: BoxDecoration(
        color: isFlipped ? Colors.white : Colors.white, // Card background color
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(2, 2),
          ),
        ],
      ),
      child: isFlipped
          ? Center(
        child: Text(
          _cards[index],
          style: GoogleFonts.sanchez(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      )
          : Stack(
        alignment: Alignment.center,
        children: [
          // Back Image Overlay
          Image.asset(
            'assets/Logo/Cherit_noback.png', // Replace with your image asset path
            fit: BoxFit.contain,
            width: 60, // Adjust width to fit the card
            height: 60, // Adjust height to fit the card
          ),
          // Optional: You can add text or other elements here if needed
        ],
      ),
    );
  }


}
