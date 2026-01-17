/// quiz_data.dart
import 'dart:math';
import 'quizoptions.dart';

// A model representing one question and its answer options.
class QuizQuestion {
  final String question;
  final String imagePath;
  // Make sure 'options' is mutable if you want to shuffle them in place.
  final List<QuizOption> options;

  QuizQuestion({
    required this.question,
    required this.imagePath,
    required this.options,
  });
}

class QuizData {
  // Original question list
  static List<QuizQuestion> questions = [
    // 1
    QuizQuestion(
      question: 'Apakah unit fungsi utama payudara?',
      imagePath: 'assets/homepage/1.png',
      options: [
        QuizOption(text: 'Alveoli', isCorrect: false),
        QuizOption(text: 'Lobul', isCorrect: true),
        QuizOption(text: 'Nod limfa', isCorrect: false),
        QuizOption(text: 'Tisu adiposa', isCorrect: false),
      ],
    ),
    // 2
    QuizQuestion(
      question:
      'Struktur manakah yang menghubungkan payudara ke dinding dada dan memberikan sokongan?',
      imagePath: 'assets/homepage/2.png',
      options: [
        QuizOption(text: 'Ligamen Cooper', isCorrect: true),
        QuizOption(text: 'Saluran mamari', isCorrect: false),
        QuizOption(text: 'Areola', isCorrect: false),
        QuizOption(text: 'Otot pektoral', isCorrect: false),
      ],
    ),
    // 3
    QuizQuestion(
      question: 'Apakah tujuan saluran mamari dalam payudara?',
      imagePath: 'assets/homepage/3.png',
      options: [
        QuizOption(text: 'Menghasilkan susu', isCorrect: false),
        QuizOption(text: 'Mengangkut susu ke puting', isCorrect: true),
        QuizOption(text: 'Menyimpan susu', isCorrect: false),
        QuizOption(text: 'Menyokong tisu payudara', isCorrect: false),
      ],
    ),
    // 4
    QuizQuestion(
      question: 'Manakah yang BUKAN sebahagian daripada anatomi payudara?',
      imagePath: 'assets/homepage/4.png',
      options: [
        QuizOption(text: 'Lobul', isCorrect: false),
        QuizOption(text: 'Tisu fibroglandular', isCorrect: false),
        QuizOption(text: 'Laring', isCorrect: true),
        QuizOption(text: 'Puting', isCorrect: false),
      ],
    ),
    // 5
    QuizQuestion(
      question:
      'Di manakah nod limfa yang berkaitan dengan payudara biasanya terletak?',
      imagePath: 'assets/homepage/5.png',
      options: [
        QuizOption(text: 'Ketiak', isCorrect: true),
        QuizOption(text: 'Abdomen', isCorrect: false),
        QuizOption(text: 'Leher', isCorrect: false),
        QuizOption(text: 'Peha', isCorrect: false),
      ],
    ),

    // 6
    QuizQuestion(
      question: 'Berapa kerap seseorang perlu melakukan pemeriksaan sendiri payudara?',
      imagePath: 'assets/homepage/6.png',
      options: [
        QuizOption(text: 'Setiap hari', isCorrect: false),
        QuizOption(text: 'Setiap minggu', isCorrect: false),
        QuizOption(text: 'Setiap bulan', isCorrect: true),
        QuizOption(text: 'Setiap tahun', isCorrect: false),
      ],
    ),
    // 7
    QuizQuestion(
      question: 'Bilakah masa terbaik untuk melakukan pemeriksaan sendiri payudara?',
      imagePath: 'assets/homepage/7.png',
      options: [
        QuizOption(text: 'Semasa haid', isCorrect: false),
        QuizOption(text: 'Sejurus selepas haid berakhir', isCorrect: true),
        QuizOption(text: 'Pada bila-bila masa dalam bulan', isCorrect: false),
        QuizOption(text: 'Sebelum tidur', isCorrect: false),
      ],
    ),
    // 8
    QuizQuestion(
      question: 'Apakah langkah pertama dalam melakukan pemeriksaan sendiri payudara?',
      imagePath: 'assets/homepage/8.png',
      options: [
        QuizOption(text: 'Berbaring dan rasakan tisu payudara', isCorrect: false),
        QuizOption(text: 'Periksa payudara di hadapan cermin', isCorrect: true),
        QuizOption(text: 'Sapukan losyen pada payudara', isCorrect: false),
        QuizOption(text: 'Periksa di bawah lengan', isCorrect: false),
      ],
    ),
    // 9
    QuizQuestion(
      question:
      'Bahagian mana pada tangan yang terbaik digunakan untuk memeriksa ketulan semasa BSE?',
      imagePath: 'assets/homepage/9.png',
      options: [
        QuizOption(text: 'Hujung jari', isCorrect: true),
        QuizOption(text: 'Tapak tangan', isCorrect: false),
        QuizOption(text: 'Buku jari', isCorrect: false),
        QuizOption(text: 'Belakang tangan', isCorrect: false),
      ],
    ),
    // 10
    QuizQuestion(
      question: 'Corak mana yang boleh digunakan untuk merasai payudara semasa BSE?',
      imagePath: 'assets/homepage/10.png',
      options: [
        QuizOption(text: 'Bulatan', isCorrect: false),
        QuizOption(text: 'Jalur menegak', isCorrect: false),
        QuizOption(text: 'Bahagian baji', isCorrect: false),
        QuizOption(text: 'Semua di atas', isCorrect: true),
      ],
    ),

    // 11
    QuizQuestion(
      question:
      'Manakah yang merupakan faktor risiko kanser payudara yang tidak boleh diubah?',
      imagePath: 'assets/homepage/11.png',
      options: [
        QuizOption(text: 'Merokok', isCorrect: false),
        QuizOption(text: 'Umur', isCorrect: true),
        QuizOption(text: 'Diet', isCorrect: false),
        QuizOption(text: 'Senaman', isCorrect: false),
      ],
    ),
    // 12
    QuizQuestion(
      question:
      'Hormon manakah yang dikaitkan dengan peningkatan risiko kanser payudara?',
      imagePath: 'assets/homepage/12.png',
      options: [
        QuizOption(text: 'Estrogen', isCorrect: true),
        QuizOption(text: 'Testosteron', isCorrect: false),
        QuizOption(text: 'Insulin', isCorrect: false),
        QuizOption(text: 'Progesteron', isCorrect: false),
      ],
    ),
    // 13
    QuizQuestion(
      question: 'Gaya hidup mana yang boleh mengurangkan risiko kanser payudara?',
      imagePath: 'assets/homepage/13.png',
      options: [
        QuizOption(text: 'Mengamalkan pemakanan sihat', isCorrect: false),
        QuizOption(text: 'Senaman secara berkala', isCorrect: false),
        QuizOption(text: 'Menghadkan pengambilan alkohol', isCorrect: false),
        QuizOption(text: 'Semua di atas', isCorrect: true),
      ],
    ),
    // 14
    QuizQuestion(
      question: 'Sejarah keluarga mana yang meningkatkan risiko kanser payudara?',
      imagePath: 'assets/homepage/14.png',
      options: [
        QuizOption(text: 'Kanser payudara pada saudara terdekat', isCorrect: false),
        QuizOption(text: 'Kanser ovari dalam keluarga', isCorrect: false),
        QuizOption(text: 'Kedua-duanya a dan b', isCorrect: true),
        QuizOption(text: 'Tiada di atas', isCorrect: false),
      ],
    ),
    // 15
    QuizQuestion(
      question:
      'Mutasi genetik mana yang dikaitkan dengan risiko kanser payudara yang lebih tinggi?',
      imagePath: 'assets/homepage/15.png',
      options: [
        QuizOption(text: 'BRCA1 dan BRCA2', isCorrect: true),
        QuizOption(text: 'TP53 dan EGFR', isCorrect: false),
        QuizOption(text: 'APC dan MLH1', isCorrect: false),
        QuizOption(text: 'HER2 dan KRAS', isCorrect: false),
      ],
    ),

    // 16
    QuizQuestion(
      question: 'Manakah yang merupakan gejala biasa kanser payudara?',
      imagePath: 'assets/homepage/16.png',
      options: [
        QuizOption(text: 'Ketulan pada payudara atau bawah lengan', isCorrect: false),
        QuizOption(text: 'Perubahan saiz atau bentuk payudara', isCorrect: false),
        QuizOption(text: 'Cecair keluar dari puting', isCorrect: false),
        QuizOption(text: 'Semua di atas', isCorrect: true),
      ],
    ),
    // 17
    QuizQuestion(
      question:
      'Jenis cecair puting manakah yang mungkin membimbangkan untuk kanser payudara?',
      imagePath: 'assets/homepage/17.png',
      options: [
        QuizOption(text: 'Jernih', isCorrect: false),
        QuizOption(text: 'Berdarah', isCorrect: true),
        QuizOption(text: 'Susu', isCorrect: false),
        QuizOption(text: 'Berair', isCorrect: false),
      ],
    ),
    // 18
    QuizQuestion(
      question: 'Perubahan kulit mana yang mungkin menunjukkan kanser payudara?',
      imagePath: 'assets/homepage/18.png',
      options: [
        QuizOption(text: 'Kemerahan atau ruam', isCorrect: false),
        QuizOption(text: 'Lekukan atau "puckering" kulit', isCorrect: false),
        QuizOption(text: 'Kulit mengelupas atau bersisik', isCorrect: false),
        QuizOption(text: 'Semua di atas', isCorrect: true),
      ],
    ),
    // 19
    QuizQuestion(
      question:
      'Ketulan yang dikaitkan dengan kanser payudara biasanya terasa seperti apa?',
      imagePath: 'assets/homepage/19.png',
      options: [
        QuizOption(text: 'Lembut dan boleh bergerak', isCorrect: false),
        QuizOption(text: 'Keras dan tidak teratur', isCorrect: true),
        QuizOption(text: 'Sakit dan sensitif', isCorrect: false),
        QuizOption(text: 'Licin dan bulat', isCorrect: false),
      ],
    ),
    // 20
    QuizQuestion(
      question:
      'Gejala manakah yang harus mendorong perundingan segera dengan profesional penjagaan kesihatan?',
      imagePath: 'assets/homepage/20.png',
      options: [
        QuizOption(text: 'Sakit berterusan pada payudara', isCorrect: false),
        QuizOption(text: 'Bengkak secara tiba-tiba pada satu payudara', isCorrect: false),
        QuizOption(text: 'Perubahan pada kedudukan atau bentuk puting', isCorrect: false),
        QuizOption(text: 'Semua di atas', isCorrect: true),
      ],
    ),
  ];

  /// Returns a new list of `QuizQuestion` where:
  ///  - The order of the questions is shuffled.
  ///  - The order of the options within each question is also shuffled.
  static List<QuizQuestion> getShuffledQuestions() {
    // Create a copy of the questions list so we don't alter the original.
    final shuffledQuestions = List<QuizQuestion>.from(questions);

    // Shuffle the list of questions.
    shuffledQuestions.shuffle();

    // Shuffle the options in each question.
    for (final question in shuffledQuestions) {
      question.options.shuffle();
    }

    return shuffledQuestions;
  }
}
