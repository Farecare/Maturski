

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'transactions_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double balans = 0;
  final supabase = Supabase.instance.client;

List<Map<String, dynamic>> transakcije = [];

@override
void initState() {
  super.initState();
  ucitajTransakcije();
}

final TextEditingController iznosController =
    TextEditingController();


Future<void> ucitajTransakcije() async {
  final user = supabase.auth.currentUser;

  if (user == null) return;

  try {
    final podaci = await supabase
        .from('transakcije')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    double noviBalans = 0;

    for (final t in podaci) {
      final iznos = (t['iznos'] as num).toDouble();

      if (t['tip'] == 'uplata') {
        noviBalans += iznos;
      } else {
        noviBalans -= iznos;
      }
    }

    if (!mounted) return;

    setState(() {
      transakcije = List<Map<String, dynamic>>.from(podaci);
      balans = noviBalans;
    });
  } catch (e) {
    debugPrint('Greška pri učitavanju: $e');
  }
}
Future<void> sacuvajTransakciju(
    String tip, double iznos) async {

  final user = supabase.auth.currentUser;

  if (user == null) {
    throw Exception('Nisi prijavljen!');
  }

  await supabase.from('transakcije').insert({
    'user_id': user.id,
    'tip': tip,
    'iznos': iznos,
  });

  await ucitajTransakcije();
}

void uplatiNovac() {
  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Uplati novac'),
        content: TextField(
          controller: iznosController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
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
          // DUGME ODUSTANI
          TextButton(
            onPressed: () {
              iznosController.clear();
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color.fromARGB(255, 10, 94, 13),
              minimumSize: const Size(170, 80),
              side: const BorderSide(
                color: Color.fromARGB(255, 10, 94, 13),
                width: 3,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text('Odustani'),
          ),

          // DUGME POTVRDI UPLATU
          ElevatedButton(
            onPressed: () async {
              double? iznos = double.tryParse(
                iznosController.text.replaceAll(',', '.'),
              );

              if (iznos != null && iznos > 0) {
                try {
                  await sacuvajTransakciju('uplata', iznos);

                  if (!mounted) return;

                  iznosController.clear();
                  Navigator.pop(dialogContext);
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Greška: $e'),
                    ),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Unesi ispravan iznos!'),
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
            child: const Text('Potvrdi uplatu'),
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
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: const Color.fromARGB(255, 10, 94, 13),
      minimumSize: const Size(170, 80),
      side: const BorderSide(
        color: Color.fromARGB(255, 10, 94, 13),
        width: 3,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    child: const Text('Odustani'),
  ),

  ElevatedButton(
    onPressed: () async {
      double? iznos = double.tryParse(
        iznosController.text.replaceAll(',', '.'),
      );

      if (iznos != null && iznos > 0 && iznos <= balans) {
        try {
          await sacuvajTransakciju('isplata', iznos);

          if (!mounted) return;

          iznosController.clear();
          Navigator.pop(context);
        } catch (e) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Greška: $e')),
          );
        }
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
  onTap: (index) {
  if (index == 0) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TransactionsScreen(),
      ),
    );
  }
},
  
  items: const [
   BottomNavigationBarItem(
  icon: Icon(Icons.receipt_long),
  label: 'Transakcije',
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
