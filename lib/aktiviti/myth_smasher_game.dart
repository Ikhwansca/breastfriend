import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/aktiviti/myth_smasher_data.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:breastfriend/utils/responsive_utils.dart';

class MythSmasherGame extends StatefulWidget {
  const MythSmasherGame({super.key});

  @override
  State<MythSmasherGame> createState() => _MythSmasherGameState();
}

// Power-up types
enum PowerUpType {
  bomb,   // Reduces time by 5 seconds
  clock,  // Freezes timer for 5 seconds (bubbles still show)
  timer,  // Adds 10 seconds to timer
}

// Floating bubble data class
class FloatingBubble {
  final MythStatement? statement;
  final PowerUpType? powerUp; // null if regular bubble, PowerUpType if power-up
  double x; // Position X (0-1)
  double y; // Position Y (0-1)
  double size; // Bubble size multiplier
  double speedY; // Vertical float speed
  double offsetPhase; // Animation phase offset
  bool isSmashed;
  bool showingResult;
  bool wasCorrect;

  FloatingBubble({
    this.statement,
    this.powerUp,
    required this.x,
    required this.y,
    required this.size,
    required this.speedY,
    required this.offsetPhase,
    this.isSmashed = false,
    this.showingResult = false,
    this.wasCorrect = false,
  });

  bool get isPowerUp => powerUp != null;
}

class _MythSmasherGameState extends State<MythSmasherGame>
    with TickerProviderStateMixin {
  static const int gameDuration = 60;
  static const int initialLives = 3;
  static const int maxBubblesOnScreen = 4;
  static const int baseSpawnInterval = 2500; // Base spawn interval in ms
  static const int minSpawnInterval = 800; // Minimum spawn interval

  int _score = 0;
  int _lives = initialLives;
  int _timeLeft = gameDuration;
  int _mythsSmashed = 0;
  bool _isGameOver = false;

  // Speed progression
  int _speedLevel = 1;
  int _currentSpawnInterval = baseSpawnInterval;

  // Power-up states
  bool _isTimeFrozen = false;
  Timer? _freezeTimer;
  String? _powerUpMessage;
  Timer? _powerUpMessageTimer;

  Timer? _gameTimer;
  Timer? _bubbleSpawnTimer;
  final Random _random = Random();

  List<MythStatement> _availableStatements = [];
  List<FloatingBubble> _bubbles = [];

  // Animation controllers
  late AnimationController _floatController;
  late AnimationController _smashController;
  late Animation<double> _smashAnimation;

  // Smash effect state
  bool _showSmashEffect = false;
  Offset _smashPosition = Offset.zero;
  int? _smashBubbleIndex;
  int _pendingScoreChange = 0;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _startGame();
  }

  void _initAnimations() {
    // Float animation for bubbles
    _floatController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    // Smash effect animation
    _smashController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _smashAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _smashController, curve: Curves.easeOut),
    );

    _smashController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _showSmashEffect = false;
          // Remove smashed bubble
          if (_smashBubbleIndex != null && _smashBubbleIndex! < _bubbles.length) {
            _bubbles.removeAt(_smashBubbleIndex!);
          }
          _smashBubbleIndex = null;
        });
      }
    });
  }

  void _startGame() {
    _availableStatements = List.from(mythStatements)..shuffle(_random);
    _bubbles = [];
    _score = 0;
    _lives = initialLives;
    _timeLeft = gameDuration;
    _mythsSmashed = 0;
    _isGameOver = false;
    _showSmashEffect = false;

    // Reset speed progression
    _speedLevel = 1;
    _currentSpawnInterval = baseSpawnInterval;

    // Reset power-up states
    _isTimeFrozen = false;
    _freezeTimer?.cancel();
    _powerUpMessage = null;
    _powerUpMessageTimer?.cancel();

    // Spawn initial bubbles
    _spawnInitialBubbles();
    _startTimer();
    _startBubbleSpawner();
  }

  void _spawnInitialBubbles() {
    for (int i = 0; i < maxBubblesOnScreen && _availableStatements.isNotEmpty; i++) {
      _spawnBubble(initialSpawn: true, index: i);
    }
  }

  void _spawnBubble({bool initialSpawn = false, int index = 0}) {
    if (_availableStatements.isEmpty) {
      _availableStatements = List.from(mythStatements)..shuffle(_random);
    }
    if (_bubbles.length >= maxBubblesOnScreen) return;

    // Count how many FACT bubbles are currently on screen (not smashed)
    int factCount = _bubbles.where((b) =>
        !b.isSmashed &&
        !b.isPowerUp &&
        b.statement != null &&
        !b.statement!.isMyth
    ).length;

    // If we have 4 or more facts on screen, force spawn a myth
    bool forceMythSpawn = factCount >= 4;

    // Decide if this should be a power-up (10% chance after first 10 seconds)
    // Don't spawn power-up if we need to force a myth
    bool spawnPowerUp = !initialSpawn &&
        !forceMythSpawn &&
        (_timeLeft < gameDuration - 10) &&
        (_random.nextDouble() < 0.10);

    // Predefined positions to match the screenshot layout (non-overlapping)
    final positions = [
      {'x': 0.55, 'y': 0.05, 'size': 0.85}, // Top right
      {'x': 0.05, 'y': 0.25, 'size': 0.9},  // Middle left
      {'x': 0.50, 'y': 0.35, 'size': 0.8},  // Middle right
      {'x': 0.08, 'y': 0.58, 'size': 0.88}, // Bottom left
    ];

    double x, y, size;
    if (initialSpawn && index < positions.length) {
      x = positions[index]['x']!;
      y = positions[index]['y']!;
      size = positions[index]['size']!;
    } else {
      // Find a non-overlapping position
      final result = _findNonOverlappingPosition();
      x = result['x']!;
      y = result['y']!;
      size = result['size']!;
    }

    if (spawnPowerUp) {
      // Spawn a power-up bubble
      const powerUpTypes = PowerUpType.values;
      final randomPowerUp = powerUpTypes[_random.nextInt(powerUpTypes.length)];

      _bubbles.add(FloatingBubble(
        powerUp: randomPowerUp,
        x: x,
        y: y,
        size: size * 0.7, // Power-ups are smaller
        speedY: 0.5 + _random.nextDouble() * 0.5,
        offsetPhase: _random.nextDouble() * 2 * pi,
      ));
    } else {
      // Spawn regular myth/fact bubble
      MythStatement statement;

      if (forceMythSpawn) {
        // Force find a MYTH statement to spawn
        int mythIndex = _availableStatements.indexWhere((s) => s.isMyth);
        if (mythIndex != -1) {
          statement = _availableStatements.removeAt(mythIndex);
        } else {
          // If no myths available, reshuffle and find one
          _availableStatements = List.from(mythStatements)..shuffle(_random);
          mythIndex = _availableStatements.indexWhere((s) => s.isMyth);
          statement = _availableStatements.removeAt(mythIndex != -1 ? mythIndex : 0);
        }
      } else {
        statement = _availableStatements.removeAt(0);
      }

      _bubbles.add(FloatingBubble(
        statement: statement,
        x: x,
        y: y,
        size: size,
        speedY: 0.5 + _random.nextDouble() * 0.5,
        offsetPhase: _random.nextDouble() * 2 * pi,
      ));
    }
  }

  // Find a position that doesn't overlap with existing bubbles
  Map<String, double> _findNonOverlappingPosition() {
    const int maxAttempts = 50;
    const double minDistance = 0.28; // Minimum distance between bubble centers

    // Predefined spawn zones to distribute bubbles evenly
    final spawnZones = [
      {'xMin': 0.0, 'xMax': 0.35, 'yMin': 0.0, 'yMax': 0.35},   // Top left
      {'xMin': 0.45, 'xMax': 0.7, 'yMin': 0.0, 'yMax': 0.35},   // Top right
      {'xMin': 0.0, 'xMax': 0.35, 'yMin': 0.35, 'yMax': 0.65},  // Middle left
      {'xMin': 0.45, 'xMax': 0.7, 'yMin': 0.35, 'yMax': 0.65},  // Middle right
      {'xMin': 0.0, 'xMax': 0.35, 'yMin': 0.55, 'yMax': 0.75},  // Bottom left
      {'xMin': 0.45, 'xMax': 0.7, 'yMin': 0.55, 'yMax': 0.75},  // Bottom right
    ];

    // Try to find a zone with no bubbles first
    for (final zone in spawnZones) {
      bool zoneOccupied = false;
      for (final bubble in _bubbles) {
        if (!bubble.isSmashed &&
            bubble.x >= zone['xMin']! && bubble.x <= zone['xMax']! &&
            bubble.y >= zone['yMin']! && bubble.y <= zone['yMax']!) {
          zoneOccupied = true;
          break;
        }
      }

      if (!zoneOccupied) {
        // Spawn in this empty zone
        final x = zone['xMin']! + _random.nextDouble() * (zone['xMax']! - zone['xMin']!);
        final y = zone['yMin']! + _random.nextDouble() * (zone['yMax']! - zone['yMin']!);
        final size = 0.75 + _random.nextDouble() * 0.2;
        return {'x': x, 'y': y, 'size': size};
      }
    }

    // Fallback: try random positions and check for overlap
    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      final x = 0.05 + _random.nextDouble() * 0.65;
      final y = 0.05 + _random.nextDouble() * 0.6;
      final size = 0.75 + _random.nextDouble() * 0.2;

      bool overlaps = false;
      for (final bubble in _bubbles) {
        if (bubble.isSmashed) continue;

        // Calculate distance between centers
        final dx = x - bubble.x;
        final dy = y - bubble.y;
        final distance = sqrt(dx * dx + dy * dy);

        // Check if distance is less than minimum required
        if (distance < minDistance) {
          overlaps = true;
          break;
        }
      }

      if (!overlaps) {
        return {'x': x, 'y': y, 'size': size};
      }
    }

    // Last resort: return a position far from existing bubbles
    double bestX = 0.35;
    double bestY = 0.35;
    double maxMinDistance = 0;

    for (int i = 0; i < 20; i++) {
      final testX = 0.05 + _random.nextDouble() * 0.65;
      final testY = 0.05 + _random.nextDouble() * 0.6;

      double minDistToAnyBubble = double.infinity;
      for (final bubble in _bubbles) {
        if (bubble.isSmashed) continue;
        final dx = testX - bubble.x;
        final dy = testY - bubble.y;
        final dist = sqrt(dx * dx + dy * dy);
        if (dist < minDistToAnyBubble) {
          minDistToAnyBubble = dist;
        }
      }

      if (minDistToAnyBubble > maxMinDistance) {
        maxMinDistance = minDistToAnyBubble;
        bestX = testX;
        bestY = testY;
      }
    }

    return {'x': bestX, 'y': bestY, 'size': 0.8};
  }

  void _startTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          // Only decrease time if not frozen
          if (!_isTimeFrozen) {
            _timeLeft--;

            // Update speed level based on elapsed time
            _updateSpeedLevel();

            if (_timeLeft <= 0) {
              _endGame();
            }
          }
        });
      }
    });
  }

  void _updateSpeedLevel() {
    // Increase speed every 10 seconds of gameplay
    int elapsedTime = gameDuration - _timeLeft;

    if (elapsedTime >= 40) {
      _speedLevel = 5;
      _currentSpawnInterval = 1000;
    } else if (elapsedTime >= 30) {
      _speedLevel = 4;
      _currentSpawnInterval = 1200;
    } else if (elapsedTime >= 20) {
      _speedLevel = 3;
      _currentSpawnInterval = 1500;
    } else if (elapsedTime >= 10) {
      _speedLevel = 2;
      _currentSpawnInterval = 2000;
    } else {
      _speedLevel = 1;
      _currentSpawnInterval = baseSpawnInterval;
    }

    // Restart bubble spawner with new interval
    _restartBubbleSpawnerIfNeeded();
  }

  int _lastSpawnInterval = baseSpawnInterval;

  void _restartBubbleSpawnerIfNeeded() {
    if (_currentSpawnInterval != _lastSpawnInterval) {
      _lastSpawnInterval = _currentSpawnInterval;
      _startBubbleSpawner();
    }
  }

  void _startBubbleSpawner() {
    _bubbleSpawnTimer?.cancel();
    _bubbleSpawnTimer = Timer.periodic(Duration(milliseconds: _currentSpawnInterval), (timer) {
      if (mounted && !_isGameOver && _bubbles.length < maxBubblesOnScreen) {
        setState(() {
          _spawnBubble();
        });
      }
    });
  }

  void _onBubbleTap(int index, Offset tapPosition) {
    if (_isGameOver || index >= _bubbles.length) return;
    if (_bubbles[index].isSmashed) return;

    HapticFeedback.mediumImpact();

    final bubble = _bubbles[index];

    setState(() {
      bubble.isSmashed = true;
      bubble.showingResult = true;

      if (bubble.isPowerUp) {
        // Handle power-up
        _activatePowerUp(bubble.powerUp!);
        bubble.wasCorrect = true;
        _pendingScoreChange = 0;
      } else if (bubble.statement != null) {
        if (bubble.statement!.isMyth) {
          // Correct! It's a myth - smash it
          bubble.wasCorrect = true;
          _score += bubble.statement!.points;
          _mythsSmashed++;
          _pendingScoreChange = bubble.statement!.points;
        } else {
          // Wrong! It's a fact - lose a life
          bubble.wasCorrect = false;
          _lives--;
          _pendingScoreChange = -10;
          if (_lives <= 0) {
            _endGame();
            return;
          }
        }
      }

      _showSmashEffect = true;
      _smashPosition = tapPosition;
      _smashBubbleIndex = index;
    });

    _smashController.reset();
    _smashController.forward();
  }

  void _activatePowerUp(PowerUpType powerUp) {
    final isMalay = globals.appLanguage == 'Bahasa Melayu';

    switch (powerUp) {
      case PowerUpType.bomb:
        // Reduce time by 5 seconds
        _timeLeft = (_timeLeft - 5).clamp(1, gameDuration);
        _showPowerUpMessage(isMalay ? 'BOM! -5 Saat' : 'BOMB! -5 Seconds');
        break;

      case PowerUpType.clock:
        // Freeze time for 5 seconds
        _isTimeFrozen = true;
        _freezeTimer?.cancel();
        _freezeTimer = Timer(const Duration(seconds: 5), () {
          if (mounted) {
            setState(() {
              _isTimeFrozen = false;
            });
          }
        });
        _showPowerUpMessage(isMalay ? 'JAM! Masa Beku 5s' : 'CLOCK! Time Frozen 5s');
        break;

      case PowerUpType.timer:
        // Add 10 seconds to timer
        _timeLeft = (_timeLeft + 10).clamp(1, 99);
        _showPowerUpMessage(isMalay ? 'PEMASA! +10 Saat' : 'TIMER! +10 Seconds');
        break;
    }
  }

  void _showPowerUpMessage(String message) {
    _powerUpMessage = message;
    _powerUpMessageTimer?.cancel();
    _powerUpMessageTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _powerUpMessage = null;
        });
      }
    });
  }

  void _endGame() {
    _gameTimer?.cancel();
    _bubbleSpawnTimer?.cancel();
    setState(() {
      _isGameOver = true;
    });
    _showGameOverDialog();
  }

  void _showGameOverDialog() {
    final isMalay = globals.appLanguage == 'Bahasa Melayu';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF5D4A4F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _lives > 0 ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                size: 80,
                color: _lives > 0 ? Colors.amber : Colors.grey,
              ),
              const SizedBox(height: 16),
              Text(
                _lives > 0
                    ? (isMalay ? 'Masa Tamat!' : 'Time\'s Up!')
                    : (isMalay ? 'Permainan Tamat!' : 'Game Over!'),
                style: GoogleFonts.sanchez(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              _buildStatRow(
                isMalay ? 'Jumlah Markah' : 'Total Score',
                '$_score',
                Icons.star,
                Colors.amber,
              ),
              const SizedBox(height: 12),
              _buildStatRow(
                isMalay ? 'Mitos Dipecahkan' : 'Myths Smashed',
                '$_mythsSmashed',
                Icons.bubble_chart,
                Colors.red,
              ),
              const SizedBox(height: 12),
              _buildStatRow(
                isMalay ? 'Nyawa Tinggal' : 'Lives Remaining',
                '$_lives',
                Icons.favorite,
                Colors.pink,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        isMalay ? 'Keluar' : 'Exit',
                        style: GoogleFonts.sanchez(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _startGame();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD04868),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        isMalay ? 'Main Lagi' : 'Play Again',
                        style: GoogleFonts.sanchez(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.sanchez(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: GoogleFonts.sanchez(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _bubbleSpawnTimer?.cancel();
    _freezeTimer?.cancel();
    _powerUpMessageTimer?.cancel();
    _floatController.dispose();
    _smashController.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isMalay = globals.appLanguage == 'Bahasa Melayu';
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF5D4A4F), // Brown/maroon background
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top header bar
              _buildHeader(isMalay),

              // Game area with bubbles
              Expanded(
                child: Stack(
                  children: [
                    // Floating bubbles
                    ..._buildBubbles(screenSize, isMalay),

                    // Smash effect overlay
                    if (_showSmashEffect)
                      _buildSmashEffect(),

                    // Power-up message overlay
                    if (_powerUpMessage != null)
                      _buildPowerUpMessageOverlay(),

                    // Freeze indicator
                    if (_isTimeFrozen)
                      _buildFreezeIndicator(isMalay),
                  ],
                ),
              ),

              // Bottom bar with score and back
              _buildBottomBar(isMalay),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPowerUpMessageOverlay() {
    return Positioned(
      top: 20,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(180),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.yellow, width: 2),
          ),
          child: Text(
            _powerUpMessage!,
            style: GoogleFonts.bangers(
              fontSize: 24,
              color: Colors.yellow,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFreezeIndicator(bool isMalay) {
    return Positioned(
      top: 60,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.blue.withAlpha(200),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.ac_unit, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                isMalay ? 'MASA BEKU!' : 'TIME FROZEN!',
                style: GoogleFonts.bangers(
                  fontSize: 16,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMalay) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.getResponsivePadding(context, 16),
        vertical: ResponsiveUtils.getResponsivePadding(context, 8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Lives (hearts)
          Row(
            children: List.generate(initialLives, (index) {
              return Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(
                  index < _lives ? Icons.favorite : Icons.favorite_border,
                  color: Colors.red,
                  size: 28,
                ),
              );
            }),
          ),

          // Game title with hammer icon
          Row(
            children: [
              Text(
                'MYTH',
                style: GoogleFonts.bangers(
                  fontSize: ResponsiveUtils.getResponsiveText(context, 24),
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Image.asset(
                  'assets/icon/hammer.png',
                  width: 24,
                  height: 24,
                  errorBuilder: (context, error, stackTrace) {
                    return const Text('🔨', style: TextStyle(fontSize: 20));
                  },
                ),
              ),
              Text(
                'SMASHER',
                style: GoogleFonts.bangers(
                  fontSize: ResponsiveUtils.getResponsiveText(context, 24),
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),

          // Timer
          Text(
            _formatTime(_timeLeft),
            style: GoogleFonts.sanchez(
              fontSize: ResponsiveUtils.getResponsiveText(context, 18),
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBubbles(Size screenSize, bool isMalay) {
    final gameAreaHeight = screenSize.height * 0.7;
    final gameAreaWidth = screenSize.width;

    return List.generate(_bubbles.length, (index) {
      final bubble = _bubbles[index];
      if (bubble.isSmashed && !bubble.showingResult) return const SizedBox.shrink();

      final bubbleSize = (screenSize.width * 0.3) * bubble.size;

      // Calculate position with floating animation
      final floatOffset = sin(_floatController.value * 2 * pi + bubble.offsetPhase) * 8;

      final left = bubble.x * (gameAreaWidth - bubbleSize);
      final top = bubble.y * (gameAreaHeight - bubbleSize) + floatOffset;

      return AnimatedBuilder(
        animation: _floatController,
        builder: (context, child) {
          return Positioned(
            left: left,
            top: top,
            child: GestureDetector(
              onTapDown: (details) {
                if (!bubble.isSmashed) {
                  _onBubbleTap(index, details.globalPosition);
                }
              },
              child: AnimatedOpacity(
                opacity: bubble.isSmashed ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: _buildBubbleWidget(bubble, bubbleSize, isMalay),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildBubbleWidget(FloatingBubble bubble, double size, bool isMalay) {
    // Handle power-up bubbles
    if (bubble.isPowerUp) {
      return _buildPowerUpBubble(bubble, size);
    }

    // Determine bubble color based on state
    Color bubbleColor;
    Color borderColor;

    if (bubble.showingResult) {
      if (bubble.wasCorrect) {
        bubbleColor = Colors.green.shade400;
        borderColor = Colors.green.shade600;
      } else {
        bubbleColor = Colors.red.shade400;
        borderColor = Colors.red.shade600;
      }
    } else {
      // Default white bubble
      bubbleColor = Colors.white;
      borderColor = Colors.grey.shade300;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bubbleColor,
        border: Border.all(color: borderColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 8,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(size * 0.1),
          child: Text(
            isMalay
                ? (bubble.statement?.malayText ?? '')
                : (bubble.statement?.englishText ?? ''),
            style: GoogleFonts.sanchez(
              fontSize: size * 0.12,
              fontWeight: FontWeight.w600,
              color: bubble.showingResult ? Colors.white : Colors.black87,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  Widget _buildPowerUpBubble(FloatingBubble bubble, double size) {
    Color bubbleColor;
    Color borderColor;
    IconData icon;
    String label;

    switch (bubble.powerUp!) {
      case PowerUpType.bomb:
        bubbleColor = Colors.red.shade600;
        borderColor = Colors.red.shade900;
        icon = Icons.local_fire_department;
        label = 'BOMB';
        break;
      case PowerUpType.clock:
        bubbleColor = Colors.blue.shade400;
        borderColor = Colors.blue.shade700;
        icon = Icons.access_time_filled;
        label = 'FREEZE';
        break;
      case PowerUpType.timer:
        bubbleColor = Colors.green.shade400;
        borderColor = Colors.green.shade700;
        icon = Icons.timer;
        label = '+TIME';
        break;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bubbleColor,
        border: Border.all(color: borderColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: bubbleColor.withAlpha(100),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: size * 0.35,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.bangers(
              fontSize: size * 0.15,
              color: Colors.white,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmashEffect() {
    return AnimatedBuilder(
      animation: _smashAnimation,
      builder: (context, child) {
        final scale = 0.5 + (_smashAnimation.value * 0.8);
        final opacity = 1.0 - (_smashAnimation.value * 0.8);

        return Positioned(
          left: _smashPosition.dx - 80,
          top: _smashPosition.dy - 150,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: scale,
              child: Column(
                children: [
                  // Score change indicator
                  if (_pendingScoreChange != 0)
                    Text(
                      _pendingScoreChange > 0 ? '+$_pendingScoreChange' : '$_pendingScoreChange',
                      style: GoogleFonts.bangers(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: _pendingScoreChange > 0 ? Colors.green : Colors.red,
                        shadows: [
                          Shadow(
                            color: Colors.black.withAlpha(100),
                            blurRadius: 4,
                            offset: const Offset(2, 2),
                          ),
                        ],
                      ),
                    ),
                  // SMASH! text with comic style
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.yellow,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(60),
                          blurRadius: 8,
                          offset: const Offset(2, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      'SMASH!',
                      style: GoogleFonts.bangers(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade800,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Hand icon
                  Image.asset(
                    'assets/icon/hand_tap.png',
                    width: 60,
                    height: 60,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.touch_app,
                        size: 50,
                        color: Colors.orange.shade300,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomBar(bool isMalay) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.getResponsivePadding(context, 16),
        vertical: ResponsiveUtils.getResponsivePadding(context, 12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Score with star
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 24),
              const SizedBox(width: 4),
              Text(
                '${isMalay ? 'MARKAH' : 'SCORE'}: $_score',
                style: GoogleFonts.sanchez(
                  fontSize: ResponsiveUtils.getResponsiveText(context, 14),
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          // Speed level indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _getSpeedLevelColor(),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withAlpha(100), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.speed,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  '${isMalay ? 'LAJU' : 'SPEED'} $_speedLevel',
                  style: GoogleFonts.bangers(
                    fontSize: ResponsiveUtils.getResponsiveText(context, 12),
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),

          // Back button
          GestureDetector(
            onTap: () {
              _gameTimer?.cancel();
              _bubbleSpawnTimer?.cancel();
              _freezeTimer?.cancel();
              _powerUpMessageTimer?.cancel();
              Navigator.pop(context);
            },
            child: Text(
              isMalay ? 'KEMBALI' : 'BACK',
              style: GoogleFonts.sanchez(
                fontSize: ResponsiveUtils.getResponsiveText(context, 14),
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getSpeedLevelColor() {
    switch (_speedLevel) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.lightGreen;
      case 3:
        return Colors.orange;
      case 4:
        return Colors.deepOrange;
      case 5:
        return Colors.red;
      default:
        return Colors.green;
    }
  }
}
