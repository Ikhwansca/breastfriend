import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'matchingmemorylist.dart'; // Ensure correct import

void showQuestionAnswerDialog(BuildContext context, List<CardItem> cards, List<bool> flipped, List<bool> matched) {
  List<Map<String, dynamic>> viewedCards = [];

  for (int i = 0; i < cards.length; i++) {
    if (flipped[i]) {
      viewedCards.add({
        "question": cards[i].isQuestion ? cards[i].content : null,
        "answer": !cards[i].isQuestion && matched[i] ? cards[i].content : null,
        "answerImage": !cards[i].isQuestion && matched[i] ? cards[i].answerImage : null,
      });
    }
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Senarai Soalan & Jawapan",
              style: GoogleFonts.sanchez(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            CarouselSlider(
              options: CarouselOptions(
                height: 250,
                autoPlay: false,
                enableInfiniteScroll: false,
                enlargeCenterPage: true,
              ),
              items: viewedCards.map((item) {
                return Builder(
                  builder: (BuildContext context) {
                    return Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      margin: const EdgeInsets.symmetric(horizontal: 5.0),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (item["question"] != null)
                              Text(
                                item["question"],
                                style: GoogleFonts.sanchez(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            const SizedBox(height: 10),
                            if (item["answer"] != null)
                              item["answerImage"] != null
                                  ? Image.asset(
                                item["answerImage"],
                                fit: BoxFit.contain,
                                height: 100,
                              )
                                  : Text(
                                item["answer"],
                                style: GoogleFonts.sanchez(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[800],
                                ),
                                textAlign: TextAlign.center,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: Text(
                "Tutup",
                style: GoogleFonts.sanchez(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
