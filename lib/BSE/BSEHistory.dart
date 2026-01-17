import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:breastfriend/BSE/BSEHistoryAnswer.dart';
import 'package:breastfriend/utils/skeleton_loading.dart';

class SejarahBSEPage extends StatefulWidget {
  @override
  _SejarahBSEPageState createState() => _SejarahBSEPageState();
}

class _SejarahBSEPageState extends State<SejarahBSEPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = true;
  List<Map<String, dynamic>> bseHistory = [];

  @override
  void initState() {
    super.initState();
    _fetchBSEHistory();
  }

  Future<void> _fetchBSEHistory() async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        QuerySnapshot snapshot = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('BSE_Answers')
            .orderBy('timestamp', descending: true)
            .get();

        setState(() {
          bseHistory = snapshot.docs.map((doc) {
            return {
              'id': doc.id,
              'timestamp': doc['timestamp'],
              'answers': doc['answers'],
            };
          }).toList();
          _isLoading = false;
        });
      } catch (e) {
        print("Error fetching BSE history: $e");
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'Unknown date';
    DateTime dateTime = timestamp.toDate();
    return "${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute}";
  }

  // Build skeleton loading placeholder for BSE history
  Widget _buildHistorySkeleton() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF3F3), Color(0xFFFDEDE5)],
        ),
      ),
      child: ShimmerEffect(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          itemCount: 5,
          itemBuilder: (context, index) {
            return Container(
              margin: const EdgeInsets.only(bottom: 16.0),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SkeletonLine(width: 250, height: 18),
                  SizedBox(height: 10),
                  SkeletonLine(width: 150, height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF3F3),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          "Sejarah BSE Anda",
          style: GoogleFonts.sanchez(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            fontSize: 30,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? _buildHistorySkeleton()
          : Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF3F3), // Light pink (top)
              Color(0xFFFDEDE5), // Soft peach-pink (bottom)
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: bseHistory.isEmpty
              ? Center(
            child: Text(
              "Tiada rekod BSE ditemui.",
              style: GoogleFonts.sanchez(fontSize: 20, color: Colors.black54),
            ),
          )
              : ListView.builder(
            itemCount: bseHistory.length,
            itemBuilder: (context, index) {
              final history = bseHistory[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BSEDetailPage(answers: history['answers']),
                    ),
                  );
                },
                child: Card(
                  elevation: 5,
                  margin: const EdgeInsets.only(bottom: 16.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Tarikh Pemeriksaan: ${_formatTimestamp(history['timestamp'])}",
                          style: GoogleFonts.sanchez(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Klik untuk melihat butiran",
                          style: GoogleFonts.sanchez(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
