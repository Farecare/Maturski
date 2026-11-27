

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
          centerTitle: true,
          title: const Text(
          'MY FINANCE ANALITICS',
           style: TextStyle(
            color: Color.fromARGB(255, 10, 94, 13),
            fontSize: 22,
            fontWeight: FontWeight.bold,
    ),
  ),
  backgroundColor: Colors.lightGreen,
),
        body: Center(
           child: Container(

    
            width: 500,
            height: 600,

            decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(20),
              ),
              
              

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
                 const Text(
                '100000',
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
                      print('Uplati novac');
                    },
                    child: const Text('Uplati novac'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:const Color.fromARGB(255, 10, 94, 13),
                      foregroundColor:Colors.white,
                      minimumSize: const Size(170,80),
                      side: const BorderSide(
                        color:Colors.white,
                        width:3,
                        ),
                      shape:RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    ),
                  ),
                  

                  const SizedBox(width: 15),

                  ElevatedButton(
                    onPressed: () {
                      print('Podigni novac');
                    },
                    child: const Text('Podigni novac'),
                      style: ElevatedButton.styleFrom(
                      backgroundColor:Colors.white,
                      foregroundColor:const Color.fromARGB(255, 10, 94, 13),
                      minimumSize: const Size(170,80),
                      side: const BorderSide(
                        color:const Color.fromARGB(255, 10, 94, 13),
                        width:3,
                        ),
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
        bottomNavigationBar: BottomNavigationBar(
  type: BottomNavigationBarType.fixed,
  currentIndex:2,
  selectedItemColor: Colors.lightGreen,
  unselectedItemColor: Colors.grey,
  
  items: const [
    BottomNavigationBarItem(
      icon: Icon(Icons.search),
      label: 'Pretraga',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.favorite),
      label: 'Omiljeno',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.home),
      label: 'Početna',
      
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.person),
      label: 'Profil',
    ),
     BottomNavigationBarItem(
      icon: Icon(Icons.person),
      label: 'Profil',
    ),
  ],
),
      ),
    );
  }
}
