import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:breastfriend/utils/responsive_utils.dart';

class QuestionnairePage extends StatefulWidget {
  const QuestionnairePage({Key? key}) : super(key: key);

  @override
  _QuestionnairePageState createState() => _QuestionnairePageState();
}

class _QuestionnairePageState extends State<QuestionnairePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<Map<String, dynamic>> _answers = [];

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'Saiz dan Bentuk Payudara: Adakah anda perasan sebarang perubahan dalam saiz atau bentuk payudara anda?',
      'answers': ['YA', 'TIDAK'],
      'followUp': {
        'YA': {
          'question': 'Adakah perubahan ini berlaku pada satu payudara atau kedua-duanya?',
          'answers': ['Satu payudara', 'Kedua-dua payudara'],
        },
      },
    },
    {
      'question': 'Penampilan Puting Payudara: Adakah kedudukan puting payudara anda kelihatan berbeza (contohnya, tertarik ke dalam atau menghala ke arah lain)?',
      'answers': ['YA', 'TIDAK'],
      'followUp': {
        'YA': {
          'question': 'Adakah perubahan puting ini baru berlaku?',
          'answers': ['YA', 'TIDAK'],
        },
      },
    },
    {
      'question': 'Keadaan Kulit Sekitar Puting: Adakah anda perasan ruam seperti ekzema, kegatalan, kemerahan, atau kulit bersisik di sekitar puting?',
      'answers': ['YA', 'TIDAK'],
      'followUp': {
        'YA': {
          'question': 'Adakah kawasan yang terjejas terhad pada puting atau merebak ke bahagian lain payudara?',
          'answers': [
            'Hanya terhad di bahagian puting sahaja',
            'Merebak ke sekitar kulit payudara'
          ],
          'followUp': {
            'Hanya terhad di bahagian puting sahaja': {
              'question': 'Adakah anda menggunakan produk baru atau mengalami jangkitan baru yang mungkin menerangkan ruam atau kemerahan tersebut?',
              'answers': [
                'Ya, saya mencuba produk baru',
                'Saya mengalami jangkitan kulit',
                'Tidak'
              ],
            },
            'Merebak ke sekitar kulit payudara': {
              'question': 'Adakah anda menggunakan produk baru atau mengalami jangkitan baru yang mungkin menerangkan ruam atau kemerahan tersebut?',
              'answers': [
                'Ya, saya mencuba produk baru',
                'Saya mengalami jangkitan kulit',
                'Tidak'
              ],
            },
          },
        },
      },
    },
    {
      'question': 'Sakit atau Ketidakselesaan Payudara: Adakah anda mengalami sakit atau ketidakselesaan pada satu payudara yang tidak hilang?',
      'answers': ['YA', 'TIDAK'],
      'followUp': {
        'YA': {
          'question': 'Adakah kesakitan itu terhad pada satu tempat atau merebak ke seluruh payudara?',
          'answers': [
            'Terhad di satu tempat',
            'Merebak ke seluruh payudara',
          ],
          'followUp': {
            'Terhad di satu tempat': {
              'question': 'Pada skala 1–10, bagaimana anda menilai kesakitan tersebut?',
              'answers': ['Ringan(1-3)', 'Sederhana(4-6)', 'Teruk(7-10)'],
            },
            'Merebak ke seluruh payudara': {
              'question': 'Pada skala 1–10, bagaimana anda menilai kesakitan tersebut?',
              'answers': ['Ringan(1-3)', 'Sederhana(4-6)', 'Teruk(7-10)'],
            },
          },
        },
      },
    },
    {
      'question': 'Tekstur atau Penampilan Kulit: Adakah anda perasan sebarang perubahan pada tekstur atau penampilan kulit pada payudara anda (contohnya, kedutan, pengecutan, atau penampilan kulit seperti kulit oren)?',
      'answers': ['YA', 'TIDAK'],
      'followUp': {
        'YA': {
          'question': 'Adakah perubahan kulit ini jelas kelihatan semasa berdiri atau berbaring?',
          'answers': [
            'Jelas di kedua dua posisi',
            'Hanya ketika berbaring',
            'Hanya ketika berdiri',
          ],
          'followUp': {
            'Jelas di kedua dua posisi': {
              'question': 'Adakah kawasan yang terjejas terasa tegang atau menebal apabila disentuh?',
              'answers': ['ya', 'tidak'],
            },
            'Hanya ketika berbaring': {
              'question': 'Adakah kawasan yang terjejas terasa tegang atau menebal apabila disentuh?',
              'answers': ['ya', 'tidak'],
            },
            'Hanya ketika berdiri': {
              'question': 'Adakah kawasan yang terjejas terasa tegang atau menebal apabila disentuh?',
              'answers': ['ya', 'tidak'],
            },
          },
        },
      },
    },
    {
      'question': 'Benjolan atau Pembengkakan: Adakah anda merasa sebarang benjolan baru, lebam, pembengkakan, atau penebalan pada salah satu payudara anda?',
      'answers': ['YA', 'TIDAK'],
      'followUp': {
        'YA': {
          'question': 'Adakah benjolan itu boleh bergerak atau tetap?',
          'answers': ['Boleh bergerak', 'Tetap'],
          'followUp': {
            'Boleh bergerak': {
              'question': 'Adakah ia terasa sakit atau tidak sakit?',
              'answers': ['Sakit', 'Tidak sakit'],
            },
            'Tetap': {
              'question': 'Adakah ia terasa sakit atau tidak sakit?',
              'answers': ['Sakit', 'Tidak sakit'],
            },
          },
        },
      },
    },
    {
      'question': 'Cecair dari Puting: Adakah terdapat sebarang cecair luar biasa keluar dari salah satu atau kedua-dua puting?',
      'answers': ['YA', 'TIDAK'],
      'followUp': {
        'YA': {
          'question': 'Apakah warna dan konsistensi cecair tersebut?',
          'answers': ['Jernih', 'Kuning', 'Berdarah', 'Lain-lain'],
          'followUp': {
            'Jernih': {
              'question': 'Adakah cecair itu keluar dari satu puting atau kedua-duanya?',
              'answers': ['Satu puting', 'Kedua-dua puting'],
            },
            'Kuning': {
              'question': 'Adakah cecair itu keluar dari satu puting atau kedua-duanya?',
              'answers': ['Satu puting', 'Kedua-dua puting'],
            },
            'Berdarah': {
              'question': 'Adakah cecair itu keluar dari satu puting atau kedua-duanya?',
              'answers': ['Satu puting', 'Kedua-dua puting'],
            },
            'Lain-lain': {
              'question': 'Adakah cecair itu keluar dari satu puting atau kedua-duanya?',
              'answers': ['Satu puting', 'Kedua-dua puting'],
            },
          },
        },
      },
    },
    {
      'question': 'Adakah anda berjaya memeriksa semua kawasan payudara, termasuk dada atas dan kawasan ketiak?',
      'answers': ['YA', 'TIDAK'],
      'followUp': {
        'TIDAK': {
          'question': 'Bahagian mana dari payudara yang anda rasa sukar untuk diperiksa?',
          'answers': [
            'Kawasan Ketiak',
            'Dada Atas',
            'Sepanjang lekuk payudara',
          ],
        },
      },
    },
    {
      'question': 'Adakah anda menggunakan teknik yang betul semasa melakukan BSE (contohnya, gerakan bulat, tekanan ringan/tegas)?',
      'answers': ['YA', 'TIDAK'],
    },
    {
      'question': 'Adakah anda berasa yakin dengan teknik anda?',
      'answers': ['YA', 'Tidak, saya masih tidak pasti'],
    },
    {
      'question': 'Jangan risau jika ini adalah kali pertama anda, cuba teruskan amalan yang baik untuk pemeriksaan seterusnya!',
      'answers': ['Selesai'],
    },
  ];

  int _currentIndex = 0;
  Map<String, dynamic>? _selectedFollowUpQuestion;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    final isTablet = screenWidth >= 600;

    // Calculate image size
    double imageSize = isSmallScreen
        ? screenWidth * 0.35
        : isTablet
            ? screenWidth * 0.25
            : screenWidth * 0.45;
    imageSize = imageSize.clamp(120.0, 250.0);

    final currentQuestion = _selectedFollowUpQuestion ?? _questions[_currentIndex];

    return Scaffold(
      body: Container(
        color: const Color(0xFFF7C3CC),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isTablet ? 600 : double.infinity,
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.getResponsivePadding(context, 16),
                      vertical: ResponsiveUtils.getResponsivePadding(context, isSmallScreen ? 16 : 32),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Top spacing for back button
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),

                        // BSE Icon
                        Container(
                          width: imageSize,
                          height: imageSize,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/icon/bseicon.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, isSmallScreen ? 24 : 40)),

                        // Question text
                        Text(
                          currentQuestion['question'] ?? '',
                          style: GoogleFonts.sanchez(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: ResponsiveUtils.getResponsiveText(context, isSmallScreen ? 18 : 20),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, isSmallScreen ? 20 : 30)),

                        // Answer buttons
                        ...List<Widget>.generate(
                          (currentQuestion['answers'] as List).length,
                          (index) {
                            final answer = (currentQuestion['answers'] as List)[index];
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.getResponsivePadding(context, 6),
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                height: ResponsiveUtils.getResponsiveButtonHeight(context, baseHeight: 50),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        ResponsiveUtils.getResponsiveBorderRadius(context, 20),
                                      ),
                                      side: const BorderSide(color: Colors.black, width: 1),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      vertical: ResponsiveUtils.getResponsivePadding(context, 12),
                                      horizontal: ResponsiveUtils.getResponsivePadding(context, 16),
                                    ),
                                  ),
                                  onPressed: () => _handleAnswer(answer),
                                  child: Text(
                                    answer,
                                    style: GoogleFonts.sanchez(
                                      fontWeight: FontWeight.bold,
                                      fontSize: ResponsiveUtils.getResponsiveText(context, isSmallScreen ? 14 : 16),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 20)),
                      ],
                    ),
                  ),
                ),
              ),

              // Back button
              Positioned(
                top: ResponsiveUtils.getResponsivePadding(context, 8),
                left: ResponsiveUtils.getResponsivePadding(context, 16),
                child: GestureDetector(
                  onTap: () {
                    if (_selectedFollowUpQuestion != null) {
                      setState(() {
                        _selectedFollowUpQuestion = null;
                      });
                    } else if (_currentIndex > 0) {
                      setState(() {
                        _currentIndex--;
                      });
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(ResponsiveUtils.getResponsivePadding(context, 8)),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x1A000000),
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                      size: ResponsiveUtils.getResponsiveIcon(context, 24),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleAnswer(String answer) {
    setState(() {
      _answers.add({'question': _questions[_currentIndex]['question'], 'answer': answer});

      Map<String, dynamic>? followUpMap;
      if (_selectedFollowUpQuestion != null) {
        final followUp = _selectedFollowUpQuestion!['followUp'];
        if (followUp != null && followUp.containsKey(answer)) {
          followUpMap = followUp[answer];
        }
      } else {
        final mainFollowUp = _questions[_currentIndex]['followUp'];
        if (mainFollowUp != null && mainFollowUp.containsKey(answer)) {
          followUpMap = mainFollowUp[answer];
        }
      }

      if (followUpMap != null) {
        _selectedFollowUpQuestion = followUpMap;
      } else {
        _selectedFollowUpQuestion = null;
        if (_currentIndex < _questions.length - 1) {
          _currentIndex++;
        } else {
          _saveAnswersToFirebase();
          _showCompletionDialog();
        }
      }
    });
  }

  void _saveAnswersToFirebase() async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        await _firestore.collection('users').doc(user.uid).collection('BSE_Answers').add({
          'timestamp': FieldValue.serverTimestamp(),
          'answers': _answers,
        });
      } catch (e) {
        debugPrint("Error saving answers to Firebase: $e");
      }
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          "Terima Kasih!",
          style: GoogleFonts.sanchez(
            fontSize: ResponsiveUtils.getResponsiveText(context, 20),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          "Anda telah melengkapkan semua soalan.",
          style: GoogleFonts.sanchez(
            fontSize: ResponsiveUtils.getResponsiveText(context, 16),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: Text(
              "Tutup",
              style: GoogleFonts.sanchez(
                fontSize: ResponsiveUtils.getResponsiveText(context, 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
