

import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('My finance analitics'),
          backgroundColor: Colors.lightGreen,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Trenutni balans: ',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.lightGreen,
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      print('Prvo dugme');
                    },
                    child: const Text('Uplati novac'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:const Color.fromARGB(255, 10, 94, 13),
                      foregroundColor:Colors.white,
                      shape:RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    ),
                  ),
                  

                  const SizedBox(width: 15),

                  ElevatedButton(
                    onPressed: () {
                      print('Drugo dugme');
                    },
                    child: const Text('Podigni novac'),
                      style: ElevatedButton.styleFrom(
                      backgroundColor:const Color.fromARGB(255, 100, 13, 7),
                      foregroundColor:const Color.fromARGB(255, 255, 255, 255),
                      shape:RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
