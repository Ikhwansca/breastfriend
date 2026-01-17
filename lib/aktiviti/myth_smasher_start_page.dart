import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/aktiviti/myth_smasher_game.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:breastfriend/utils/responsive_utils.dart';

class MythSmasherStartPage extends StatelessWidget {
  const MythSmasherStartPage({Key? key}) : super(key: key);

  Widget _buildBulletPoint(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(
              fontSize: ResponsiveUtils.getResponsiveText(context, 16),
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.sanchez(
                fontSize: ResponsiveUtils.getResponsiveText(context, 15),
                color: Colors.black87,
                height: 1.4,
              ),
              textAlign: TextAlign.justify,
            ),
          ),
        ],
      ),
    );
  }

  void _showInstructions(BuildContext context) {
    final isMalay = globals.appLanguage == 'Bahasa Melayu';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: Text(
            isMalay ? 'CARA PERMAINAN' : 'HOW TO PLAY',
            style: GoogleFonts.bangers(
              fontSize: ResponsiveUtils.getResponsiveText(context, 24),
              fontWeight: FontWeight.bold,
              color: const Color(0xFF5D4A4F),
              letterSpacing: 1,
            ),
            textAlign: TextAlign.center,
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                _buildBulletPoint(
                  context,
                  isMalay
                      ? 'Satu pernyataan akan dipaparkan di skrin.'
                      : 'A statement will appear on the screen.',
                ),
                _buildBulletPoint(
                  context,
                  isMalay
                      ? 'Pemain perlu menentukan sama ada pernyataan tersebut adalah MITOS atau FAKTA.'
                      : 'Players must decide if the statement is a MYTH or a FACT.',
                ),
                _buildBulletPoint(
                  context,
                  isMalay
                      ? 'Pemain perlu menekan gelembung jika mereka percaya pernyataan itu adalah MITOS.'
                      : 'Players tap the bubble if they believe the statement is a MYTH.',
                ),
                _buildBulletPoint(
                  context,
                  isMalay
                      ? 'Ketikan yang betul pada MITOS akan memecahkan gelembung dan memberi markah.'
                      : 'Tapping a MYTH correctly will smash the bubble and award points.',
                ),
                _buildBulletPoint(
                  context,
                  isMalay
                      ? 'Ketikan yang salah pada FAKTA akan menyebabkan pemain kehilangan satu nyawa.'
                      : 'Tapping a FACT incorrectly will cause the player to lose one life.',
                ),
                _buildBulletPoint(
                  context,
                  isMalay
                      ? 'Pemain perlu mengawasi masa semasa bermain.'
                      : 'Players must watch the countdown timer while playing.',
                ),
                _buildBulletPoint(
                  context,
                  isMalay
                      ? 'Pemain digalakkan mengumpul sebanyak mungkin markah sebelum masa tamat.'
                      : 'Players should collect as many points as possible before the timer ends.',
                ),
                const SizedBox(height: 16),
                // Lives info box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200, width: 2),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.favorite, color: Colors.red, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isMalay
                              ? 'Anda bermula dengan 3 nyawa. Permainan tamat jika semua nyawa habis!'
                              : 'You start with 3 lives. Game ends if all lives are lost!',
                          style: GoogleFonts.sanchez(
                            fontSize: ResponsiveUtils.getResponsiveText(context, 14),
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Color legend
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMalay ? 'Petunjuk Warna:' : 'Color Guide:',
                        style: GoogleFonts.sanchez(
                          fontSize: ResponsiveUtils.getResponsiveText(context, 14),
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isMalay ? 'MITOS - Ketik untuk pecahkan!' : 'MYTH - Tap to smash!',
                            style: GoogleFonts.sanchez(
                              fontSize: ResponsiveUtils.getResponsiveText(context, 13),
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isMalay ? 'FAKTA - Jangan ketik!' : 'FACT - Don\'t tap!',
                            style: GoogleFonts.sanchez(
                              fontSize: ResponsiveUtils.getResponsiveText(context, 13),
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF5D4A4F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Text(
                isMalay ? 'Tutup' : 'Close',
                style: GoogleFonts.sanchez(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMalay = globals.appLanguage == 'Bahasa Melayu';
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0xFF5D4A4F), // Brown/maroon background matching game
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Decorative floating bubbles in background
              ...List.generate(6, (index) {
                final positions = [
                  {'x': 0.1, 'y': 0.15, 'size': 60.0},
                  {'x': 0.75, 'y': 0.1, 'size': 50.0},
                  {'x': 0.05, 'y': 0.45, 'size': 45.0},
                  {'x': 0.85, 'y': 0.4, 'size': 55.0},
                  {'x': 0.15, 'y': 0.7, 'size': 40.0},
                  {'x': 0.8, 'y': 0.65, 'size': 48.0},
                ];
                return Positioned(
                  left: screenSize.width * positions[index]['x']!,
                  top: screenSize.height * positions[index]['y']!,
                  child: Opacity(
                    opacity: 0.3,
                    child: Container(
                      width: positions[index]['size']!,
                      height: positions[index]['size']!,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withAlpha(40),
                        border: Border.all(color: Colors.white.withAlpha(60), width: 2),
                      ),
                    ),
                  ),
                );
              }),

              // Main content
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.getResponsivePadding(context, 24),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Game Title with hammer
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'MYTH',
                            style: GoogleFonts.bangers(
                              fontSize: ResponsiveUtils.getResponsiveText(context, 42),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 2,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withAlpha(80),
                                  blurRadius: 8,
                                  offset: const Offset(2, 2),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Image.asset(
                              'assets/icon/hammer.png',
                              width: 40,
                              height: 40,
                              errorBuilder: (context, error, stackTrace) {
                                return const Text('🔨', style: TextStyle(fontSize: 32));
                              },
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'SMASHER',
                        style: GoogleFonts.bangers(
                          fontSize: ResponsiveUtils.getResponsiveText(context, 42),
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2,
                          shadows: [
                            Shadow(
                              color: Colors.black.withAlpha(80),
                              blurRadius: 8,
                              offset: const Offset(2, 2),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),

                      // Subtitle
                      Text(
                        isMalay
                            ? 'Pecahkan Mitos, Kumpul Markah!'
                            : 'Smash Myths, Collect Points!',
                        style: GoogleFonts.sanchez(
                          fontSize: ResponsiveUtils.getResponsiveText(context, 18),
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 40)),

                      // Main bubble icon
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade300, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(40),
                              blurRadius: 15,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.bubble_chart,
                                size: 50,
                                color: const Color(0xFF5D4A4F),
                              ),
                              Text(
                                isMalay ? 'KETIK!' : 'TAP!',
                                style: GoogleFonts.bangers(
                                  fontSize: 18,
                                  color: const Color(0xFF5D4A4F),
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 40)),

                      // Game info cards
                      Container(
                        padding: EdgeInsets.all(
                          ResponsiveUtils.getResponsivePadding(context, 16),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(30),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withAlpha(50), width: 2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildInfoItem(
                              context,
                              Icons.timer,
                              '60s',
                              isMalay ? 'Masa' : 'Time',
                            ),
                            Container(
                              width: 1,
                              height: 50,
                              color: Colors.white.withAlpha(50),
                            ),
                            _buildInfoItem(
                              context,
                              Icons.favorite,
                              '3',
                              isMalay ? 'Nyawa' : 'Lives',
                            ),
                            Container(
                              width: 1,
                              height: 50,
                              color: Colors.white.withAlpha(50),
                            ),
                            _buildInfoItem(
                              context,
                              Icons.star,
                              '+10',
                              isMalay ? 'Markah' : 'Points',
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 32)),

                      // How to Play Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _showInstructions(context),
                          icon: const Icon(Icons.help_outline, color: Colors.white),
                          label: Text(
                            isMalay ? 'Cara Permainan' : 'How to Play',
                            style: GoogleFonts.sanchez(
                              fontSize: ResponsiveUtils.getResponsiveText(context, 16),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withAlpha(40),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Colors.white.withAlpha(80), width: 2),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: ResponsiveUtils.getResponsivePadding(context, 16),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),

                      // Start Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MythSmasherGame(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD04868),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: ResponsiveUtils.getResponsivePadding(context, 18),
                            ),
                            elevation: 8,
                            shadowColor: Colors.black.withAlpha(60),
                          ),
                          child: Text(
                            isMalay ? 'MULA' : 'START',
                            style: GoogleFonts.bangers(
                              fontSize: ResponsiveUtils.getResponsiveText(context, 24),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 3,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.bangers(
            fontSize: ResponsiveUtils.getResponsiveText(context, 22),
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.sanchez(
            fontSize: ResponsiveUtils.getResponsiveText(context, 12),
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}
