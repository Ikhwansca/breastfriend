@override
Widget build(BuildContext context) {
  final bool isMalay = globals.appLanguage == 'Bahasa Melayu'; // ✅ Get app language

  return _buildCardButton(
    label: buttonText,
    imagePath: 'assets/icon/bseicon.png',
    isDisabled: nextBSEDate == null,  // ✅ Disable button if no BSE date is set
    onTap: () {
      if (nextBSEDate != null) {
        DateTime today = DateTime.now();
        Duration difference = nextBSEDate!.difference(today);

        print("DEBUG: Current app language is ${globals.appLanguage}"); // ✅ Debugging language
        if (difference.inDays > 0) {
          // ✅ Language-based message selection
          String title = isMalay ? "Pemeriksaan Awal" : "Early Examination";
          String content = isMalay
              ? "Kami perasan anda ingin melakukan PEMERIKSAAN KENDIRI lebih awal daripada tarikh yang disyorkan. Teruskan?"
              : "We noticed that you want to do a SELF-EXAMINATION earlier than the recommended date. Proceed?";
          String cancelText = isMalay ? "Batal" : "Cancel";
          String proceedText = isMalay ? "Teruskan" : "Proceed";

          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(
                title,
                style: GoogleFonts.sanchez(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              content: Text(
                content,
                style: GoogleFonts.sanchez(fontSize: 16),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // ✅ Close dialog
                  },
                  child: Text(
                    cancelText,
                    style: GoogleFonts.sanchez(fontSize: 16, color: Colors.red),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);  // ✅ Close dialog
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => BSEPage()),
                    );
                  },
                  child: Text(
                    proceedText,
                    style: GoogleFonts.sanchez(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        } else {
          // ✅ Proceed to BSEPage if it's the right date or later
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => BSEPage()),
          );
        }
      } else {
        // ✅ Handle case where no date is set
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isMalay ? 'Tarikh tidak tersedia.' : 'Date not available.',
            ),
          ),
        );
      }
    },
  );
}
@override
Widget build(BuildContext context) {
  final bool isMalay = globals.appLanguage == 'Bahasa Melayu'; // ✅ Get app language

  return _buildCardButton(
    label: buttonText,
    imagePath: 'assets/icon/bseicon.png',
    isDisabled: nextBSEDate == null,  // ✅ Disable button if no BSE date is set
    onTap: () {
      if (nextBSEDate != null) {
        DateTime today = DateTime.now();
        Duration difference = nextBSEDate!.difference(today);

        print("DEBUG: Current app language is ${globals.appLanguage}"); // ✅ Debugging language
        if (difference.inDays > 0) {
          // ✅ Language-based message selection
          String title = isMalay ? "Pemeriksaan Awal" : "Early Examination";
          String content = isMalay
              ? "Kami perasan anda ingin melakukan PEMERIKSAAN KENDIRI lebih awal daripada tarikh yang disyorkan. Teruskan?"
              : "We noticed that you want to do a SELF-EXAMINATION earlier than the recommended date. Proceed?";
          String cancelText = isMalay ? "Batal" : "Cancel";
          String proceedText = isMalay ? "Teruskan" : "Proceed";

          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(
                title,
                style: GoogleFonts.sanchez(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              content: Text(
                content,
                style: GoogleFonts.sanchez(fontSize: 16),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // ✅ Close dialog
                  },
                  child: Text(
                    cancelText,
                    style: GoogleFonts.sanchez(fontSize: 16, color: Colors.red),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);  // ✅ Close dialog
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => BSEPage()),
                    );
                  },
                  child: Text(
                    proceedText,
                    style: GoogleFonts.sanchez(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        } else {
          // ✅ Proceed to BSEPage if it's the right date or later
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => BSEPage()),
          );
        }
      } else {
        // ✅ Handle case where no date is set
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isMalay ? 'Tarikh tidak tersedia.' : 'Date not available.',
            ),
          ),
        );
      }
    },
  );
}
