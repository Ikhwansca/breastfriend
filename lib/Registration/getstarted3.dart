import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:breastfriend/globals.dart' as globals;
import 'package:breastfriend/Registration/getstarted4.dart';
import 'package:breastfriend/Registration/registration_progress_bar.dart';
import 'package:breastfriend/utils/responsive_utils.dart';

class BirthdayPage extends StatefulWidget {
  final String userName;
  final String gender;

  const BirthdayPage({Key? key, required this.userName, required this.gender}) : super(key: key);

  @override
  State<BirthdayPage> createState() => _BirthdayPageState();
}

class _BirthdayPageState extends State<BirthdayPage> {
  final TextEditingController dayController = TextEditingController();
  final TextEditingController monthController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  DateTime? selectedDate;
  DateTime focusedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    dayController.addListener(_autoValidateDate);
    monthController.addListener(_autoValidateDate);
    yearController.addListener(_autoValidateDate);
  }

  @override
  void dispose() {
    dayController.dispose();
    monthController.dispose();
    yearController.dispose();
    super.dispose();
  }

  void _autoValidateDate() {
    final day = dayController.text.padLeft(2, '0');
    final month = monthController.text.padLeft(2, '0');
    final year = yearController.text;

    if (day.length == 2 && month.length == 2 && year.length == 4) {
      if (_isValidDate(day, month, year)) {
        final input = '$day/$month/$year';
        try {
          final parsedDate = DateFormat('dd/MM/yyyy').parseStrict(input);
          setState(() {
            selectedDate = parsedDate;
            focusedDay = parsedDate;
          });
        } catch (e) {
          _showError(_translate('Invalid date. Please check your input.', 'Tarikh tidak sah. Sila semak semula.'));
        }
      } else {
        setState(() => selectedDate = null);
        _showError(_translate(
            'Invalid date. Ensure DD is 1-31, MM is 1-12, and YYYY is valid.',
            'Tarikh tidak sah. Pastikan HH ialah 1-31, BB ialah 1-12, dan TTTT adalah sah.'));
      }
    } else {
      setState(() => selectedDate = null);
    }
  }

  bool _isValidDate(String day, String month, String year) {
    final int? d = int.tryParse(day);
    final int? m = int.tryParse(month);
    final int? y = int.tryParse(year);

    if (d == null || m == null || y == null) return false;
    if (m < 1 || m > 12) return false;
    if (d < 1 || d > DateTime(y, m + 1, 0).day) return false;
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, style: GoogleFonts.sanchez())),
    );
  }

  String _translate(String english, String malay) {
    return globals.appLanguage == 'English' ? english : malay;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/background/nature_background.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.getResponsivePadding(context, 24),
                  vertical: ResponsiveUtils.getResponsivePadding(context, 16),
                ),
                child: Column(
                  children: [
                    // Back button and Progress Bar Row
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: ResponsiveUtils.getResponsiveIcon(context, 40),
                            height: ResponsiveUtils.getResponsiveIcon(context, 40),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(26),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.arrow_back,
                              color: const Color(0xFFD04868),
                              size: ResponsiveUtils.getResponsiveIcon(context, 24),
                            ),
                          ),
                        ),
                        const Expanded(
                          child: RegistrationProgressBar(currentStep: 3),
                        ),
                        SizedBox(width: ResponsiveUtils.getResponsiveIcon(context, 40)),
                      ],
                    ),

                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),

                    _buildInfoCard(),
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),
                    _buildCalendar(),
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),
                    _buildContinueButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: Column(
        children: [
          Text(
            _translate('What is your date of birth?', 'Bilakah tarikh lahir anda?'),
            style: GoogleFonts.sanchez(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            _translate(
                'Please input your birthday in DD/MM/YYYY format.',
                'Sila masukkan tarikh lahir anda dalam format HH/BB/TTTT.'),
            style: GoogleFonts.sanchez(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildInputField(dayController, _translate('DD', 'HH'), 2),
              const SizedBox(width: 10),
              const Text('/', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              _buildInputField(monthController, _translate('MM', 'BB'), 2),
              const SizedBox(width: 10),
              const Text('/', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              _buildInputField(yearController, _translate('YYYY', 'TTTT'), 4),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black87, width: 2),
      ),
      child: TableCalendar(
        firstDay: DateTime(1900),
        lastDay: DateTime.now(),
        focusedDay: focusedDay,
        selectedDayPredicate: (day) => isSameDay(day, selectedDate),
        availableCalendarFormats: const {
          CalendarFormat.month: 'Month',
        },
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
        ),
        calendarStyle: CalendarStyle(
          todayDecoration: BoxDecoration(color: Colors.pinkAccent.shade100, shape: BoxShape.circle),
          selectedDecoration: const BoxDecoration(color: Color(0xFFD04868), shape: BoxShape.circle),
        ),
        onDaySelected: (selectedDay, newFocusedDay) {
          setState(() {
            selectedDate = selectedDay;
            focusedDay = newFocusedDay;
            // Update text fields when calendar date is selected
            _updateTextFieldsFromDate(selectedDay);
          });
        },
        onPageChanged: (newFocusedDay) {
          focusedDay = newFocusedDay;
        },
      ),
    );
  }

  void _updateTextFieldsFromDate(DateTime date) {
    // Remove listeners temporarily to avoid triggering validation
    dayController.removeListener(_autoValidateDate);
    monthController.removeListener(_autoValidateDate);
    yearController.removeListener(_autoValidateDate);

    // Update text fields
    dayController.text = date.day.toString().padLeft(2, '0');
    monthController.text = date.month.toString().padLeft(2, '0');
    yearController.text = date.year.toString();

    // Re-add listeners
    dayController.addListener(_autoValidateDate);
    monthController.addListener(_autoValidateDate);
    yearController.addListener(_autoValidateDate);
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          if (selectedDate != null) {
            String formattedDate = DateFormat('dd/MM/yyyy').format(selectedDate!);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SetUpAccountPage(
                  userName: widget.userName,
                  gender: widget.gender,
                  birthday: formattedDate,
                ),
              ),
            );
          } else {
            _showError(_translate('Please select a valid date of birth.', 'Sila pilih tarikh lahir yang sah.'));
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFD04868),
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(_translate('CONTINUE', 'TERUSKAN'), style: GoogleFonts.sanchez(fontSize: 18, color: Colors.white)),
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String hint, int maxLength) {
    return SizedBox(
      width: maxLength == 4 ? 90 : 65,
      height: 60,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        maxLength: maxLength,
        textAlign: TextAlign.center,
        style: GoogleFonts.sanchez(fontSize: 20, fontWeight: FontWeight.bold),
        decoration: InputDecoration(hintText: hint, counterText: '', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
      ),
    );
  }
}
