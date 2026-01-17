import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SejarahHaidPage extends StatefulWidget {
  @override
  _SejarahHaidPageState createState() => _SejarahHaidPageState();
}

class _SejarahHaidPageState extends State<SejarahHaidPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = true;
  List<Map<String, dynamic>> haidHistory = [];

  @override
  void initState() {
    super.initState();
    _fetchHaidHistory();
  }

  /// 🔹 Fetch Haid history from Firestore
  Future<void> _fetchHaidHistory() async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        QuerySnapshot snapshot = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('haid_history')
            .orderBy('timestamp', descending: true)
            .get();

        setState(() {
          haidHistory = snapshot.docs.map((doc) {
            return {
              'id': doc.id,
              'haid_date': doc['haid_date'] ?? 'Unknown date',
              'month': doc['month'] ?? 'Unknown month',
              'year': doc['year'] ?? 'Unknown year',
              'timestamp': doc['timestamp'],
            };
          }).toList();
          _isLoading = false;
        });
      } catch (e) {
        print("❌ Error fetching Haid history: $e");
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// 🔹 Format timestamp to readable date
  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'Unknown date';
    DateTime dateTime = timestamp.toDate();
    return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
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
          "Sejarah Haid Anda",
          style: GoogleFonts.sanchez(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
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
          child: haidHistory.isEmpty
              ? Center(
            child: Text(
              "Tiada rekod Haid ditemui.",
              style: GoogleFonts.sanchez(fontSize: 20, color: Colors.black54),
            ),
          )
              : ListView.builder(
            itemCount: haidHistory.length,
            itemBuilder: (context, index) {
              final history = haidHistory[index];
              return Card(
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
                        "Tarikh Haid: ${history['haid_date']}",
                        style: GoogleFonts.sanchez(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Bulan: ${history['month']}, ${history['year']}",
                        style: GoogleFonts.sanchez(
                          fontSize: 16,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Disimpan pada: ${_formatTimestamp(history['timestamp'])}",
                        style: GoogleFonts.sanchez(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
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
