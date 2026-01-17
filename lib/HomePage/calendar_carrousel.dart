import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:intl/intl.dart';

class CalendarCarousel extends StatelessWidget {
  final DateTime currentDate;

  const CalendarCarousel({Key? key, required this.currentDate}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get the number of days in the current month
    final int totalDays = DateTime(currentDate.year, currentDate.month + 1, 0).day;

    // Generate a list of DateTime objects for the entire month
    List<DateTime> monthDays = List.generate(
      totalDays,
          (index) => DateTime(currentDate.year, currentDate.month, index + 1),
    );

    // Find the index of today's date
    final int todayIndex = currentDate.day - 1;

    return CarouselSlider.builder(
      options: CarouselOptions(
        height: 200, // Increased height for larger cards
        enlargeCenterPage: true, // Make the center card larger
        viewportFraction: 0.45, // Width of cards relative to screen
        initialPage: todayIndex, // Automatically focus on today's date
        enableInfiniteScroll: false, // Prevent infinite scrolling
        scrollPhysics: const BouncingScrollPhysics(),
      ),
      itemCount: monthDays.length,
      itemBuilder: (context, index, realIndex) {
        final date = monthDays[index];
        final bool isToday = index == todayIndex;

        return Container(
          width: isToday ? 250 : 200, // Larger width for today
          margin: const EdgeInsets.symmetric(horizontal: 4), // Spacing between cards
          decoration: BoxDecoration(
            color: isToday ? Colors.pinkAccent : Colors.white,
            borderRadius: BorderRadius.circular(24), // Rounded corners
            border: Border.all(
              color: Colors.black, // Black border
              width: 2, // Border thickness
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                DateFormat('d').format(date), // Day
                style: GoogleFonts.roboto(
                  fontSize: isToday ? 56 : 40, // Larger font for today
                  fontWeight: FontWeight.bold,
                  color: isToday ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                DateFormat('MMM', 'ms').format(date).toUpperCase(), // Month
                style: GoogleFonts.roboto(
                  fontSize: isToday ? 32 : 32, // Larger font for today
                  fontWeight: FontWeight.bold,
                  color: isToday ? Colors.white70 : Colors.black54,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
