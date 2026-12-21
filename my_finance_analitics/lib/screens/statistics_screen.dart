import 'package:flutter/material.dart';

class StatistikaScreen extends StatelessWidget {
  const StatistikaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'STATISTIKA',
          style: TextStyle(
            color: Color.fromARGB(255, 10, 94, 13),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.lightGreen,
      ),

      body: Container(
        color: const Color(0xFFF5F7F2),
        child: const Center(
          child: Text(
            'Ovdje će biti tvoja statistika.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
