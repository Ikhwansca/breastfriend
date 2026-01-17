import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'confirmation_popup.dart';

class EditCalendarPopup {
  static void showPopup(BuildContext context, Function(DateTime) onDateSelected) {
    int popupMonth = DateTime.now().month;
    int popupYear = DateTime.now().year;
    int? popupSelectedDay;

    bool isConfirmationPage = false; // Flag to switch content
    DateTime? confirmedDate;

    final List<String> weekdays = ["M", "T", "W", "T", "F", "S", "S"];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStatePopup) {
            int daysInMonth = DateTime(popupYear, popupMonth + 1, 0).day;

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                width: MediaQuery.of(context).size.width - 16,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF3E3E3E),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: isConfirmationPage
                    ? ConfirmationPopup(
                  selectedDate: confirmedDate!,
                  onClose: () => Navigator.pop(context),
                )
                    : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Text(
                      "Kemaskini Waktu Haid",
                      style: GoogleFonts.sanchez(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Month Navigation
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            setStatePopup(() {
                              if (popupMonth == 1) {
                                popupMonth = 12;
                                popupYear--;
                              } else {
                                popupMonth--;
                              }
                            });
                          },
                          icon: const Icon(Icons.arrow_left, color: Colors.white),
                        ),
                        Text(
                          "${_monthName(popupMonth)}, $popupYear",
                          style: GoogleFonts.sanchez(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setStatePopup(() {
                              if (popupMonth == 12) {
                                popupMonth = 1;
                                popupYear++;
                              } else {
                                popupMonth++;
                              }
                            });
                          },
                          icon: const Icon(Icons.arrow_right, color: Colors.white),
                        ),
                      ],
                    ),

                    // Calendar Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 42,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemBuilder: (context, index) {
                        int firstDayOfMonth =
                            DateTime(popupYear, popupMonth, 1).weekday;
                        int day = index - firstDayOfMonth + 2;
                        bool isInMonth = day > 0 && day <= daysInMonth;

                        return GestureDetector(
                          onTap: isInMonth
                              ? () {
                            setStatePopup(() {
                              popupSelectedDay = day;
                            });
                          }
                              : null,
                          child: Container(
                            decoration: BoxDecoration(
                              color: popupSelectedDay == day
                                  ? Colors.pinkAccent
                                  : Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                isInMonth ? "$day" : "",
                                style: GoogleFonts.sanchez(
                                  color: popupSelectedDay == day
                                      ? Colors.white
                                      : Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),

                    // Save Button
                    ElevatedButton(
                      onPressed: () {
                        if (popupSelectedDay != null) {
                          setStatePopup(() {
                            confirmedDate =
                                DateTime(popupYear, popupMonth, popupSelectedDay!);
                            isConfirmationPage = true;
                          });
                        }
                      },
                      child: const Text("Simpan"),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static String _monthName(int month) {
    const months = [
      "JANUARI",
      "FEBRUARI",
      "MAC",
      "APRIL",
      "MEI",
      "JUN",
      "JULAI",
      "OGOS",
      "SEPTEMBER",
      "OKTOBER",
      "NOVEMBER",
      "DISEMBER"
    ];
    return months[month - 1];
  }
}
