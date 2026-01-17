import 'package:flutter/material.dart';

// Breast marker model class
class BreastMarker {
  final Alignment position;
  final String title;
  final String description;

  // Optional image path for markers that have a custom image
  final String? imageAsset;

  BreastMarker({
    required this.position,
    required this.title,
    required this.description,
    // Optional image path for markers that have a custom image
    this.imageAsset,   // Make this optional
  });
}

// List of breast anatomy slide images
final List<String> anatomyImageList = [
  'assets/anatomi/1.png',  // Index 0
  'assets/anatomi/2.png',  // Index 1
  'assets/anatomi/3.png',  // Index 2 (Slide 3 - Markers needed)
  'assets/anatomi/4.png',  // Index 3 (Slide 4 - Markers needed)
  'assets/anatomi/5.png',
  'assets/anatomi/6.png',
  'assets/anatomi/7.png',
  'assets/anatomi/8.png',
  'assets/anatomi/9.png',
  'assets/anatomi/10.png',
  'assets/anatomi/11.png',
  'assets/anatomi/12.png',
  'assets/anatomi/13.png',
  'assets/anatomi/14.png',
  'assets/anatomi/15.png',
  'assets/anatomi/16.png',
  'assets/anatomi/17.png',
  // Index 4 (Slide 5 - Markers needed)
];

// Marker data for slides at index 2, 3, and 4 (Slides 3, 4, 5)
final Map<int, List<BreastMarker>> anatomyMarkers = {
  2: [  // Markers for Slide 3 (Index 2)
    BreastMarker(
      position: Alignment(0.5, -0.2),
      title: 'Aksila (Ketiak)',
      description: 'Kawasan nodus limfa utama',
    ),
    BreastMarker(
      position: Alignment(0.0, 0.3),
      title: 'Lipatan Inframamari',
      description: 'Sempadan bawah payudara',
    ),
    BreastMarker(
      position: Alignment(0.0, 0.08),
      title: 'Puting - Areola',
      description: 'Kawasan pengeluaran susu',
    ),
  ],
  3: [  // Markers for Slide 4 (Index 3)
    BreastMarker(
      position: Alignment(-0.2, -0.05),
      title: 'LOBUS',
      description: '',
      imageAsset: 'assets/anatomi/20.png',

    ),
    BreastMarker(
      position: Alignment(0.5, -0.35),
      title: 'TISU ADIPOSA',
      description: '',
      imageAsset: 'assets/anatomi/18.png',
    ),
    BreastMarker(
      position: Alignment(-1.0, 0.1),
      title: 'PUTING',
      description: '',
    ),
    BreastMarker(
      position: Alignment(-0.5, 0.25),
      title: 'SALURAN SUSU',
      description: '',
      imageAsset: 'assets/anatomi/20.png',
    ),
    BreastMarker(
      position: Alignment(0.2, 0.45),
      title: 'BEKALAN DARAH',
      description: '',
      imageAsset: 'assets/anatomi/21.png',
    ),
    BreastMarker(
      position: Alignment(0.3, 0.25),
      title: 'TISU \nSOKONGAN',
      description: '',
      imageAsset: 'assets/anatomi/19.png',
    ),
  ],
};

