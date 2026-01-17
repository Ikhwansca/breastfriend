class CardItem {
  final String content;
  final bool isQuestion;
  final String? answerText;
  final String? answerImage;
  final bool isImage;  // New property to differentiate between text and image content

  CardItem({
    required this.content,
    required this.isQuestion,
    this.answerText,
    this.answerImage,
    this.isImage = false,  // Default value is false (assuming text content)
  });
}

List<CardItem> cardPairs = [
  // Anatomy - Text-Image Pairs
  CardItem(content: "Areola", isQuestion: true, answerImage: "assets/matchingmemory/1.png", isImage: false),
  CardItem(content: "assets/matchingmemory/1.png", isQuestion: false, answerImage: "assets/matchingmemory/1.png", isImage: true),

  CardItem(content: "Mammogram", isQuestion: true, answerImage: "assets/matchingmemory/2.png", isImage: false),
  CardItem(content: "assets/matchingmemory/2.png", isQuestion: false, answerImage: "assets/matchingmemory/2.png", isImage: true),

  // Text-Text Pairs
  CardItem(content: "Unit utama payudara", isQuestion: true, answerText: "Lobus", isImage: false),
  CardItem(content: "Lobus", isQuestion: false, isImage: false),

  CardItem(content: "Fungsi lobus", isQuestion: true, answerText: "Menghasilkan susu", isImage: false),
  CardItem(content: "Menghasilkan susu", isQuestion: false, isImage: false),

  CardItem(content: "Bahagian payudara yang paling kerap terdapat ketulan", isQuestion: true, answerText: "Kuadran atas luar", isImage: false),
  CardItem(content: "Kuadran atas luar", isQuestion: false, isImage: false),

  // Image-Image Pairs
  CardItem(content: "Lobul payudara", isQuestion: true, answerImage: "assets/matchingmemory/3.png", isImage: false),
  CardItem(content: "assets/matchingmemory/3.png", isQuestion: false, answerImage: "assets/matchingmemory/3.png", isImage: true),

  CardItem(content: "Lipatan inframamari", isQuestion: true, answerImage: "assets/matchingmemory/4.png", isImage: false),
  CardItem(content: "assets/matchingmemory/4.png", isQuestion: false, answerImage: "assets/matchingmemory/4.png", isImage: true),

  // Myths vs Facts
  CardItem(content: "Kanser payudara hanya menyerang wanita?", isQuestion: true, answerText: "Mitos", isImage: false),
  CardItem(content: "Mitos", isQuestion: false, isImage: false),

  // ========== ANATOMI PAYUDARA ==========
  // Text-Text Pairs
  CardItem(content: "Fungsi duktus", isQuestion: true, answerText: "Mengalirkan susu ke puting", isImage: false),
  CardItem(content: "Mengalirkan susu ke puting", isQuestion: false, isImage: false),

  CardItem(content: "Ligamen yang memberikan bentuk dan struktur pada payudara", isQuestion: true, answerText: "Ligamen Cooper", isImage: false),
  CardItem(content: "Ligamen Cooper", isQuestion: false, isImage: false),

  CardItem(content: "Tanda Anatomi Payudara", isQuestion: true, answerText: "Puting dan lipatan inframamari", isImage: false),
  CardItem(content: "Puting dan lipatan inframamari", isQuestion: false, isImage: false),

  // Text-Image Pairs
  CardItem(content: "Nod Limfa", isQuestion: true, answerImage: "assets/matchingmemory/5.png", isImage: false),
  CardItem(content: "assets/matchingmemory/5.png", isQuestion: false, answerImage: "assets/matchingmemory/5.png", isImage: true),

  CardItem(content: "Kuadran Atas Luar", isQuestion: true, answerImage: "assets/matchingmemory/6.png", isImage: false),
  CardItem(content: "assets/matchingmemory/6.png", isQuestion: false, answerImage: "assets/matchingmemory/6.png", isImage: true),

  CardItem(content: "Kuadran Atas Dalam", isQuestion: true, answerImage: "assets/matchingmemory/7.png", isImage: false),
  CardItem(content: "assets/matchingmemory/7.png", isQuestion: false, answerImage: "assets/matchingmemory/7.png", isImage: true),

  CardItem(content: "Kuadran Bawah Luar", isQuestion: true, answerImage: "assets/matchingmemory/8.png", isImage: false),
  CardItem(content: "assets/matchingmemory/8.png", isQuestion: false, answerImage: "assets/matchingmemory/8.png", isImage: true),

  CardItem(content: "Kuadran Bawah Dalam", isQuestion: true, answerImage: "assets/matchingmemory/9.png", isImage: false),
  CardItem(content: "assets/matchingmemory/9.png", isQuestion: false, answerImage: "assets/matchingmemory/9.png", isImage: true),

  // ... Add similar pairs for other quadrants using their respective images
  CardItem(content: "Ekor 'Spence'", isQuestion: true, answerImage: "assets/matchingmemory/10.png", isImage: false),
  CardItem(content: "assets/matchingmemory/10.png", isQuestion: false, answerImage: "assets/matchingmemory/10.png", isImage: true),

  // ========== TANDA & GEJALA ==========
  CardItem(content: "Gejala biasa kanser payudara?", isQuestion: true, answerText: "Ketulan, Perubahan saiz payudara, Lelehan dari puting, Kulit berkedut", isImage: false),
  CardItem(content: "Ketulan, Perubahan saiz payudara, Lelehan dari puting, Kulit berkedut", isQuestion: false, isImage: false),

  // Image-Image Pairs
  CardItem(content: "Retraksi Puting", isQuestion: true, answerImage: "assets/matchingmemory/11.png", isImage: false),
  CardItem(content: "assets/matchingmemory/11.png", isQuestion: false, answerImage: "assets/matchingmemory/11.png", isImage: true),

  CardItem(content: "Keluaran cecair puting", isQuestion: true, answerImage: "assets/matchingmemory/12.png", isImage: false),
  CardItem(content: "assets/matchingmemory/12.png", isQuestion: false, answerImage: "assets/matchingmemory/12.png", isImage: true),

  // ========== FAKTOR RISIKO ==========
  CardItem(content: "Faktor risiko gaya hidup", isQuestion: true, answerText: "Kurang bersenam", isImage: false),
  CardItem(content: "Kurang bersenam", isQuestion: false, isImage: false),

  CardItem(content: "Faktor genetik", isQuestion: true, answerText: "Mutasi gen BRCA1 atau BRCA2", isImage: false),
  CardItem(content: "Mutasi gen BRCA1 atau BRCA2", isQuestion: false, isImage: false),

  // Image-Answer Pairs
  CardItem(content: "Merokok meningkatkan risiko kanser payudara", isQuestion: true, answerImage: "assets/matchingmemory/12.png", isImage: false),
  CardItem(content: "assets/matchingmemory/12.png", isQuestion: false, answerImage: "assets/matchingmemory/12.png", isImage: true),

  // ========== BSE ==========
  CardItem(content: "Berapa kerap BSE perlu dilakukan?", isQuestion: true, answerText: "Sebulan sekali / Setiap bulan", isImage: false),
  CardItem(content: "Sebulan sekali / Setiap bulan", isQuestion: false, isImage: false),

  CardItem(content: "Posisi terbaik untuk melakukan BSE", isQuestion: true, answerText: "Berdiri di hadapan cermin, Berbaring", isImage: false),
  CardItem(content: "Berdiri di hadapan cermin, Berbaring", isQuestion: false, isImage: false),

  // Image-Answer Pairs
  CardItem(content: "Gerakan kecil dan bulat untuk merasakan ketulan", isQuestion: true, answerImage: "assets/matchingmemory/13.png", isImage: false),
  CardItem(content: "assets/matchingmemory/13.png", isQuestion: false, answerImage: "assets/matchingmemory/13.png", isImage: true),

  // ========== SARINGAN ==========
  CardItem(content: "Umur yang disyorkan mammogram", isQuestion: true, answerText: "Bermula 40–50 tahun", isImage: false),
  CardItem(content: "Bermula 40–50 tahun", isQuestion: false, isImage: false),


  // ========== MITOS vs FAKTA ==========
  CardItem(content: "Semua Ketulan adalah tanda kanser?", isQuestion: true, answerText: "Mitos", isImage: false),
  CardItem(content: "Mitos", isQuestion: false, isImage: false),

  CardItem(content: "Warna yang dikaitkan dengan kesedaran kanser payudara?", isQuestion: true, answerText: "Merah jambu", isImage: false),
  CardItem(content: "Merah jambu", isQuestion: false, isImage: false),
];

