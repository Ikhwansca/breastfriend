import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'dart:math';

class MatchingMemoryGameLevel5 extends StatefulWidget {
  const MatchingMemoryGameLevel5({Key? key}) : super(key: key);

  @override
  _MatchingMemoryGameLevel5State createState() => _MatchingMemoryGameLevel5State();
}

class _MatchingMemoryGameLevel5State extends State<MatchingMemoryGameLevel5>
    with SingleTickerProviderStateMixin {
  final backgroundColor = const Color(0xFF5D4A4F);

  // 4x4 grid => 16 cards => 8 pairs
  final int _columns = 4;
  final int _rows = 4;
  final double _cardWidth = 100;
  final double _cardHeight = 150;
  final double _horizontalSpacing = 8;
  final double _verticalSpacing = 8;
  final double _padding = 16;

  late List<String> _cards;
  late List<bool> _flipped;
  late List<bool> _matched;

  int? _firstCardIndex;
  int _matchedPairs = 0;
  int _score = 0;
  int _timeElapsed = 0;

  /// Tracks how many consecutive mismatches (to reshuffle every 5).
  int _mismatchCount = 0;

  late AnimationController _controller;
  late Animation<double> _shuffleAnimation;

  late List<String> _originalOrder;
  late List<String> _finalOrder;
  List<Offset> _cardOffsets = [];

  bool _showStar = false;
  double _starTop = 300;
  late Timer _starTimer;
  Timer? _gameTimer;
  Timer? _reshuffleTimer;

  @override
  void initState() {
    super.initState();

    // Show the rule pop-up for level 5
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showLevelRuleDialog();
    });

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
    final questions = ['A','B','C','D','E','F','G','H']; // 8 pairs for 4x4
    final answers = List<String>.from(questions);

    _cards = [...questions, ...answers];
    _cards.shuffle(Random());
    _originalOrder = List.from(_cards);

    _flipped = List<bool>.filled(_cards.length, true); // start face-up
    _matched = List<bool>.filled(_cards.length, false);
    _matchedPairs = 0;
    _score = 0;
    _timeElapsed = 0;
    _mismatchCount = 0; // reset for each new game

    // Start main game timer
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _timeElapsed++;
      });
    });

    // After 60s, reshuffle the deck automatically (the "extra rule")
    _reshuffleTimer?.cancel();
    _reshuffleTimer = Timer(const Duration(seconds: 60), () {
      // Only reshuffle if game not finished
      if (_matchedPairs < _cards.length ~/ 2) {
        _reshuffleDeck();
      }
    });

    setState(() {
      _firstCardIndex = null;
    });

    // After preview (2s), flip down and do an initial shuffle offset
    Timer(const Duration(seconds: 2), () {
      setState(() {
        _flipped = List<bool>.filled(_cards.length, false);
      });

      _finalOrder = List.from(_originalOrder);
      _performRandomSwaps(_finalOrder, 5);

      _cardOffsets = [];
      for (int i = 0; i < _originalOrder.length; i++) {
        final card = _originalOrder[i];
        final finalIndex = _finalOrder.indexOf(card);

        final originalPos = _cardPosition(i);
        final finalPos = _cardPosition(finalIndex);

        final diff = originalPos - finalPos;
        _cardOffsets.add(diff);
      }

      _controller.forward(from: 0).then((_) {
        setState(() {
          _cards = List.from(_finalOrder);
        });
      });
    });
  }

  void _showLevelRuleDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Center(
          child: Text(
            "Tahap 5 : Mustahil",
            style: GoogleFonts.sanchez(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Colors.black87,
            ),
          ),
        ),
        content: Text(
          "1) Setiap 60 saat, kad akan di-reshuffle secara automatik!\n"
              "2) Setiap 5 kali percubaan salah, kad juga di-reshuffle semula!\n\n"
              "Bersedia untuk cabaran yang mustahil?",
          style: GoogleFonts.sanchez(
            fontSize: 16,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'OK',
              style: GoogleFonts.sanchez(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _reshuffleDeck() {
    // Reshuffle deck if game not done
    if (_matchedPairs == _cards.length ~/ 2) return; // if game is finished, skip

    setState(() {
      _finalOrder = List.from(_cards);
      _performRandomSwaps(_finalOrder, 8);
      _cardOffsets = [];

      for (int i = 0; i < _cards.length; i++) {
        final card = _cards[i];
        final finalIndex = _finalOrder.indexOf(card);

        final originalPos = _cardPosition(i);
        final finalPos = _cardPosition(finalIndex);
        final diff = originalPos - finalPos;
        _cardOffsets.add(diff);
      }

      _controller.forward(from: 0).then((_) {
        setState(() {
          _cards = List.from(_finalOrder);
        });
      });
    });
  }

  void _performRandomSwaps(List<String> list, int swapsCount) {
    final rand = Random();
    for (int i = 0; i < swapsCount; i++) {
      final index1 = rand.nextInt(list.length);
      final index2 = rand.nextInt(list.length);
      if (index1 != index2) {
        final temp = list[index1];
        list[index1] = list[index2];
        list[index2] = temp;
      }
    }
  }

  Offset _cardPosition(int index) {
    final col = index % _columns;
    final row = index ~/ _columns;

    final x = _padding + col * (_cardWidth + _horizontalSpacing);
    final y = _padding + row * (_cardHeight + _verticalSpacing);

    return Offset(x, y);
  }

  int _countOpenCards() {
    int count = 0;
    for (int i = 0; i < _flipped.length; i++) {
      if (_flipped[i] && !_matched[i]) {
        count++;
      }
    }
    return count;
  }

  void _onCardTapped(int index) {
    if (_flipped[index] || _matched[index]) {
      return; // ignoring "zoomed card" for simplicity
    }

    // Limit 2 unmatched open cards at a time
    if (_countOpenCards() >= 2) {
      return;
    }

    setState(() {
      _flipped[index] = true;

      if (_firstCardIndex == null) {
        _firstCardIndex = index;
      } else {
        // Check match
        if (_cards[_firstCardIndex!] == _cards[index]) {
          _matched[_firstCardIndex!] = true;
          _matched[index] = true;
          _matchedPairs++;

          _score += 10;
          _showFloatingStar();
        } else {
          // Mismatch => minus 2 points
          _score -= 2;

          // Increase mismatch count; reshuffle if it hits 5
          _mismatchCount++;
          if (_mismatchCount >= 5) {
            _mismatchCount = 0; // reset mismatch
            _reshuffleDeck();
          }

          // Show mismatch snack
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Kad tidak sepadan! Cuba lagi."),
              duration: Duration(seconds: 1),
              backgroundColor: Colors.redAccent,
            ),
          );

          final firstCard = _firstCardIndex!;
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

    // Check if game is done
    if (_matchedPairs == _cards.length ~/ 2) {
      _showGameCompletionDialog();
    }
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

  void _showGameCompletionDialog() {
    _gameTimer?.cancel();
    _reshuffleTimer?.cancel();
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

  @override
  void dispose() {
    _controller.dispose();
    _gameTimer?.cancel();
    _reshuffleTimer?.cancel();
    _starTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pairsLeft = (_cards.length ~/ 2) - _matchedPairs;
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'TAHAP 5 : MUSTAHIL',
                    style: GoogleFonts.sanchez(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '1) Setiap 60s, kad akan di-shuffle\n'
                        '2) Setiap 5 mismatch, kad di-shuffle lagi!',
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
                        'Pairs left: $pairsLeft/8',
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

                            var offset = Offset.zero;
                            if (_cardOffsets.isNotEmpty && origIndex < _cardOffsets.length) {
                              offset = _cardOffsets[origIndex] * (1 - _shuffleAnimation.value);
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
