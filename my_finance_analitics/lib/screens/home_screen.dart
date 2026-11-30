

import 'package:flutter/material.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double balans = 0;

final TextEditingController iznosController =
    TextEditingController();

void uplatiNovac() {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Uplati novac'),
        content: TextField(
          controller: iznosController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Unesi iznos',
            labelStyle: TextStyle(
              color: const Color.fromARGB(255, 10, 94, 13)
            ),
            
            suffixText: 'KM ',
            border: OutlineInputBorder(),
            focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(
            color:const Color.fromARGB(255, 10, 94, 13),
            width: 2.5,
  ),
),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              iznosController.clear();
              Navigator.pop(context);
            },
            child: const Text('Odustani'),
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
          ElevatedButton(
            onPressed: () {
              double? iznos = double.tryParse(
                iznosController.text.replaceAll(',', '.'),
              );

              if (iznos != null && iznos > 0) {
                setState(() {
                  balans += iznos;
                });

                iznosController.clear();
                Navigator.pop(context);
              }
            },
            child: const Text('Potvrdi uplatu'),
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
        ],
      );
      
    },
  );
}
 
void podigniNovac() {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Podigni novac'),
        content: TextField(
          controller: iznosController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Unesi iznos',
            labelStyle: TextStyle(
              color: Color.fromARGB(255, 10, 94, 13),
            ),
            suffixText: 'KM',
            border: OutlineInputBorder(),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: Color.fromARGB(255, 10, 94, 13),
                width: 2.5,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              iznosController.clear();
              Navigator.pop(context);
            },
            child: const Text('Odustani'),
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

          ElevatedButton(
            onPressed: () {
              double? iznos = double.tryParse(
                iznosController.text.replaceAll(',', '.'),
              );

              if (iznos != null && iznos > 0 && iznos <= balans) {
                setState(() {
                  balans -= iznos;
                });

                iznosController.clear();
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Unesi ispravan iznos. Nemaš dovoljno novca!'),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 10, 94, 13),
              foregroundColor: Colors.white,
              minimumSize: const Size(170, 80),
              side: const BorderSide(
                color: Colors.white,
                width: 3,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text('Potvrdi isplatu'),
          ),
        ],
      );
    },
  );
}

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
                   color:const Color.fromARGB(255, 10, 94, 13),
                ),
              ),

              const SizedBox(height: 20),
                 Text(
                '${balans.toStringAsFixed(2)} KM',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color:const Color.fromARGB(255, 10, 94, 13),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: uplatiNovac, 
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
                    onPressed: podigniNovac,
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
