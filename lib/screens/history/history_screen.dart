import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Screen listing recent game match records.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'MATCH HISTORY',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: Text(
          'No games played yet',
          style: GoogleFonts.poppins(fontSize: 16),
        ),
      ),
    );
  }
}
