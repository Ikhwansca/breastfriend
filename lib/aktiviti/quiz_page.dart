/// quiz_page.dart
import 'package:flutter/material.dart';
import 'dart:async'; // For Timer functionality
import 'quiz_data.dart';  // Import QuizData for questions
import 'quizoptions.dart'; // Import QuizOption class

class QuizPage extends StatefulWidget {
  final int startingIndex; // Starting index for the quiz, typically 0

  const QuizPage({Key? key, required this.startingIndex}) : super(key: key);

  @override
  _QuizPageState createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  // The randomized list of questions we'll use in this quiz session.
  List<QuizQuestion> randomizedQuestions = [];

  int currentIndex = 0;
  int? selectedOptionIndex; // Index of the selected option in the current question
  int timerDuration = 30;   // Default timer duration (seconds)
  Timer? timer;
  int remainingTime = 30;   // Tracks remaining time for the current question

  @override
  void initState() {
    super.initState();

    // Get a shuffled version of the questions on quiz start
    randomizedQuestions = QuizData.getShuffledQuestions();

    // Start from the widget's startingIndex
    currentIndex = widget.startingIndex;

    // Initialize and start the timer for the first question
    startTimer();
  }

  @override
  void dispose() {
    timer?.cancel(); // Cancel the timer when the page is disposed
    super.dispose();
  }

  // Helper function to format time in mm:ss
  String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void startTimer() {
    timer?.cancel(); // Cancel any existing timer

    setState(() {
      remainingTime = timerDuration;
    });

    // If the user chooses unlimited time (timerDuration = -1), do not start the timer
    if (timerDuration == -1) return;

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingTime > 0) {
        setState(() {
          remainingTime--;
        });
      } else {
        t.cancel();
        handleNextQuestion(false); // Force move if no selection
      }
    });
  }

  void handleNextQuestion(bool isUserTriggered) {
    if (currentIndex < randomizedQuestions.length - 1) {
      setState(() {
        currentIndex++;
        selectedOptionIndex = null; // Reset selection for next question
        startTimer(); // Restart the timer
      });
    } else {
      timer?.cancel();
      Navigator.pop(context); // Exit the quiz (or do something else)
    }
  }

  // Let users pick a new timer duration (30s, 3m, or unlimited)
  void showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Set Timer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('30 seconds'),
                onTap: () {
                  setState(() {
                    timerDuration = 30;
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('3 minutes'),
                onTap: () {
                  setState(() {
                    timerDuration = 180;
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Unlimited'),
                onTap: () {
                  setState(() {
                    timerDuration = -1;
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // A small helper to determine if "Next" button is enabled
  bool get isNextEnabled => selectedOptionIndex != null;

  @override
  Widget build(BuildContext context) {
    // Retrieve the current question from our randomized list
    final question = randomizedQuestions[currentIndex];

    // Some styling
    final backgroundColor = const Color(0xFF5D4A4F);
    final cardColor = const Color(0xFFFFB6C1);
    final selectedCardColor = Colors.greenAccent.withOpacity(0.8);
    final textColor = Colors.white;

    // Calculate progress from 0.0 to 1.0
    // If timerDuration = -1 => unlimited time => progress always 0 (or skip)
    final progress = (timerDuration > 0)
        ? (1 - remainingTime / timerDuration)
        : 0.0;

    // Responsive image height (16:9 ratio)
    final screenWidth = MediaQuery.of(context).size.width;
    final imageHeight = screenWidth * 9 / 16;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Kuiz Fakta', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: showSettingsDialog,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Full-width image
          Image.asset(
            question.imagePath,
            width: double.infinity,
            height: imageHeight,
            fit: BoxFit.cover,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Question Text
                  Text(
                    question.question,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  // A Grid of 4 answer options
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                      ),
                      itemCount: question.options.length,
                      itemBuilder: (context, index) {
                        final option = question.options[index];
                        final isSelected = selectedOptionIndex == index;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedOptionIndex = index;
                            });
                          },
                          child: Card(
                            color: isSelected ? selectedCardColor : cardColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 4,
                            child: Center(
                              child: Text(
                                option.text,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),
                  // Progress bar + Next/Finish button
                  Stack(
                    children: [
                      // Solid green background (the full bar)
                      Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      // Progress overlay (red portion)
                      FractionallySizedBox(
                        widthFactor: progress,
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      // The Next / Finish button (centered on top)
                      Center(
                        child: ElevatedButton(
                          onPressed: isNextEnabled
                              ? () => handleNextQuestion(true)
                              : null, // Disabled if no selection
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            elevation: 0,
                          ),
                          child: Text(
                            currentIndex < randomizedQuestions.length - 1
                                ? 'Next (${formatTime(remainingTime)})'
                                : 'Finish (${formatTime(remainingTime)})',
                            style: const TextStyle(
                              fontSize: 18,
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
            ),
          ),
        ],
      ),
    );
  }
}
