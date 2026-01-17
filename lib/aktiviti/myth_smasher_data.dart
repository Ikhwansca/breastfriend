class MythStatement {
  final String englishText;
  final String malayText;
  final bool isMyth; // true = MYTH (should tap), false = FACT (should not tap)
  final int points;

  const MythStatement({
    required this.englishText,
    required this.malayText,
    required this.isMyth,
    this.points = 10,
  });
}

const List<MythStatement> mythStatements = [
  MythStatement(
    englishText: 'Most breast lumps are cancer',
    malayText: 'Kebanyakan ketulan payudara adalah kanser',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Men can get breast cancer.',
    malayText: 'Lelaki juga boleh mendapat kanser payudara.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Only older people get it.',
    malayText: 'Hanya orang yang lebih tua sahaja mendapat kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'A lump is the only sign.',
    malayText: 'Ketulan adalah satu-satunya tanda kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Wearing a wired bra causes cancer',
    malayText: 'Memakai bra berwayar menyebabkan kanser.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Breast self-examination can prevent breast cancer.',
    malayText: 'Pemeriksaan sendiri payudara boleh mencegah kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Exercise reduces risk of getting breast cancer.',
    malayText: 'Senaman mengurangkan risiko mendapat kanser payudara.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Caffeine causes breast cancer',
    malayText: 'Kafein menyebabkan kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'No family history means safe from breast cancer',
    malayText: 'Tiada sejarah keluarga bermakna selamat daripada kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Young women do not need to learn about breast self-examination.',
    malayText: 'Wanita muda tidak perlu belajar tentang pemeriksaan sendiri payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Breastfeeding reduces risk',
    malayText: 'Penyusuan susu ibu mengurangkan risiko kanser payudara.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Stress causes breast cancer',
    malayText: 'Tekanan stres menyebabkan kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Dense breasts have a higher risk of breast cancer',
    malayText: 'Payudara yang padat mempunyai risiko kanser payudara yang lebih tinggi.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Obesity increases risk of breast cancer',
    malayText: 'Obesiti meningkatkan risiko kanser payudara.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'If there is no pain, there is no breast problem.',
    malayText: 'Jika tiada rasa sakit, bermakna tiada masalah pada payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Breast self-examination should be done once a month.',
    malayText: 'Pemeriksaan sendiri payudara perlu dilakukan sekali sebulan.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Changes in breast shape or skin can be warning signs of breast cancer.',
    malayText: 'Perubahan pada bentuk atau kulit payudara boleh menjadi tanda kanser payudara.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast self-examination can be done during a shower or while lying down.',
    malayText: 'Pemeriksaan sendiri payudara boleh dilakukan semasa mandi atau ketika berbaring.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast lumps can feel hard, soft, or rubbery.',
    malayText: 'Ketulan payudara boleh terasa keras, lembut, atau kenyal.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast self-examination does not require special equipment.',
    malayText: 'Pemeriksaan sendiri payudara tidak memerlukan peralatan khas.',
    isMyth: false,
  ),
  // Additional myths and facts (50+ more)
  MythStatement(
    englishText: 'Deodorant or antiperspirant causes breast cancer.',
    malayText: 'Deodoran atau antiperspirant menyebabkan kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Small breasts mean lower cancer risk.',
    malayText: 'Payudara kecil bermaksud risiko kanser lebih rendah.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Mammograms can detect breast cancer early.',
    malayText: 'Mamogram boleh mengesan kanser payudara lebih awal.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast cancer only affects women over 50.',
    malayText: 'Kanser payudara hanya menjejaskan wanita berumur lebih 50 tahun.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Injuries to the breast can cause cancer.',
    malayText: 'Kecederaan pada payudara boleh menyebabkan kanser.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Early detection improves survival rates.',
    malayText: 'Pengesanan awal meningkatkan kadar kelangsungan hidup.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Hair dye causes breast cancer.',
    malayText: 'Pewarna rambut menyebabkan kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Breast cancer can be hereditary.',
    malayText: 'Kanser payudara boleh diwarisi.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'All breast cancers form a lump.',
    malayText: 'Semua kanser payudara membentuk ketulan.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Maintaining a healthy weight reduces risk.',
    malayText: 'Mengekalkan berat badan sihat mengurangkan risiko.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Cell phones cause breast cancer when kept in bra.',
    malayText: 'Telefon bimbit menyebabkan kanser payudara jika disimpan dalam bra.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'BRCA gene mutation increases cancer risk.',
    malayText: 'Mutasi gen BRCA meningkatkan risiko kanser.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Sugar feeds breast cancer cells.',
    malayText: 'Gula memberi makan sel kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Regular screening is important for early detection.',
    malayText: 'Saringan berkala penting untuk pengesanan awal.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast implants cause cancer.',
    malayText: 'Implan payudara menyebabkan kanser.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Alcohol consumption increases breast cancer risk.',
    malayText: 'Pengambilan alkohol meningkatkan risiko kanser payudara.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Only women with symptoms need mammograms.',
    malayText: 'Hanya wanita dengan gejala memerlukan mamogram.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Nipple discharge can be a warning sign.',
    malayText: 'Discaj puting boleh menjadi tanda amaran.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Tight clothing causes breast cancer.',
    malayText: 'Pakaian ketat menyebabkan kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Hormone replacement therapy can increase risk.',
    malayText: 'Terapi penggantian hormon boleh meningkatkan risiko.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast cancer is always fatal.',
    malayText: 'Kanser payudara sentiasa membawa maut.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Clinical breast exams are recommended annually.',
    malayText: 'Pemeriksaan payudara klinikal disyorkan setiap tahun.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Eating soy products causes breast cancer.',
    malayText: 'Memakan produk soya menyebabkan kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Family history on father\'s side matters too.',
    malayText: 'Sejarah keluarga dari sebelah bapa juga penting.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast cancer is contagious.',
    malayText: 'Kanser payudara berjangkit.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Skin dimpling can indicate breast cancer.',
    malayText: 'Lekukan kulit boleh menunjukkan kanser payudara.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Mammograms are too painful to get regularly.',
    malayText: 'Mamogram terlalu menyakitkan untuk dilakukan secara berkala.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Starting periods early increases risk.',
    malayText: 'Memulakan haid awal meningkatkan risiko.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Eating organic food prevents breast cancer.',
    malayText: 'Makan makanan organik mencegah kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Late menopause can increase breast cancer risk.',
    malayText: 'Menopaus lewat boleh meningkatkan risiko kanser payudara.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Vitamin supplements cure breast cancer.',
    malayText: 'Suplemen vitamin menyembuhkan kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Having children later in life increases risk.',
    malayText: 'Mempunyai anak lewat dalam kehidupan meningkatkan risiko.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast cancer only runs in families.',
    malayText: 'Kanser payudara hanya berlaku dalam keluarga.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Inverted nipples should be checked by a doctor.',
    malayText: 'Puting terbalik perlu diperiksa oleh doktor.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'You can feel all breast cancers.',
    malayText: 'Anda boleh merasai semua kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Radiation exposure increases cancer risk.',
    malayText: 'Pendedahan radiasi meningkatkan risiko kanser.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Natural remedies can replace cancer treatment.',
    malayText: 'Rawatan semula jadi boleh menggantikan rawatan kanser.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Not having children increases breast cancer risk.',
    malayText: 'Tidak mempunyai anak meningkatkan risiko kanser payudara.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast cancer disappears on its own.',
    malayText: 'Kanser payudara hilang dengan sendirinya.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Redness or warmth in breast can be a sign.',
    malayText: 'Kemerahan atau kehangatan pada payudara boleh menjadi tanda.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Only older women need mammograms.',
    malayText: 'Hanya wanita yang lebih tua memerlukan mamogram.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Genetic testing can identify high-risk individuals.',
    malayText: 'Ujian genetik boleh mengenal pasti individu berisiko tinggi.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast cancer treatment always means losing a breast.',
    malayText: 'Rawatan kanser payudara sentiasa bermakna kehilangan payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Breast pain is usually not cancer.',
    malayText: 'Sakit payudara biasanya bukan kanser.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Microwave ovens cause breast cancer.',
    malayText: 'Ketuhar gelombang mikro menyebabkan kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Swollen lymph nodes under arm can indicate cancer.',
    malayText: 'Nodus limfa bengkak di bawah ketiak boleh menunjukkan kanser.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast cancer is caused by bad luck only.',
    malayText: 'Kanser payudara disebabkan oleh nasib malang sahaja.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Women should know how their breasts normally look and feel.',
    malayText: 'Wanita harus tahu bagaimana rupa dan rasa payudara mereka yang normal.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Fertility treatments cause breast cancer.',
    malayText: 'Rawatan kesuburan menyebabkan kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Ultrasound can help detect breast abnormalities.',
    malayText: 'Ultrasound boleh membantu mengesan keabnormalan payudara.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Black women don\'t get breast cancer.',
    malayText: 'Wanita berkulit hitam tidak mendapat kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'MRI can be used for breast cancer screening.',
    malayText: 'MRI boleh digunakan untuk saringan kanser payudara.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast cancer spreads if exposed to air during surgery.',
    malayText: 'Kanser payudara merebak jika terdedah kepada udara semasa pembedahan.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Biopsies are used to confirm breast cancer diagnosis.',
    malayText: 'Biopsi digunakan untuk mengesahkan diagnosis kanser payudara.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Wearing black bras causes breast cancer.',
    malayText: 'Memakai bra hitam menyebabkan kanser payudara.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Breast cancer can occur in breast tissue under armpit.',
    malayText: 'Kanser payudara boleh berlaku pada tisu payudara di bawah ketiak.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Sleeping with bra on causes cancer.',
    malayText: 'Tidur dengan memakai bra menyebabkan kanser.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Some breast cancers grow slowly over many years.',
    malayText: 'Sesetengah kanser payudara tumbuh perlahan selama bertahun-tahun.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast cancer only occurs in one breast at a time.',
    malayText: 'Kanser payudara hanya berlaku pada satu payudara pada satu masa.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Treatment options depend on cancer type and stage.',
    malayText: 'Pilihan rawatan bergantung pada jenis dan peringkat kanser.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Only lumps that hurt are cancerous.',
    malayText: 'Hanya ketulan yang sakit adalah kanser.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Chemotherapy, radiation, and surgery are common treatments.',
    malayText: 'Kemoterapi, radiasi, dan pembedahan adalah rawatan biasa.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Breast cancer vaccines exist and work.',
    malayText: 'Vaksin kanser payudara wujud dan berfungsi.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Support groups can help cancer patients emotionally.',
    malayText: 'Kumpulan sokongan boleh membantu pesakit kanser secara emosi.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Positive thinking alone can cure cancer.',
    malayText: 'Pemikiran positif sahaja boleh menyembuhkan kanser.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Regular follow-ups are important after treatment.',
    malayText: 'Susulan berkala penting selepas rawatan.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'Cancer screening causes more harm than good.',
    malayText: 'Saringan kanser menyebabkan lebih banyak kemudaratan daripada kebaikan.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Breast reconstruction is an option after mastectomy.',
    malayText: 'Pembinaan semula payudara adalah pilihan selepas mastektomi.',
    isMyth: false,
  ),
  MythStatement(
    englishText: 'All breast lumps need to be removed immediately.',
    malayText: 'Semua ketulan payudara perlu dibuang dengan segera.',
    isMyth: true,
  ),
  MythStatement(
    englishText: 'Breast cancer survival rates have improved over time.',
    malayText: 'Kadar kelangsungan hidup kanser payudara telah meningkat dari masa ke masa.',
    isMyth: false,
  ),
];
