import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Screen displaying game result statistics and replay options.
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'MISSION RESULTS',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: Text(
          'Results Overview',
          style: GoogleFonts.poppins(fontSize: 16),
        ),
      ),
    );
  }
}
