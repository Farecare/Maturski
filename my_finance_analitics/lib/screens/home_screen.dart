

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
    final TextEditingController komentarController =
    TextEditingController();

final TextEditingController ostaloController =
    TextEditingController();
final TextEditingController komentarUplateController =
    TextEditingController();
    

String odabranaKategorija = 'Hrana i piće';

final List<String> kategorije = [
  'Hrana i piće',
  'Gorivo',
  'Odjeća i obuća',
  'Računi',
  'Zabava',
  'Zdravlje',
  'Kupovina',
  'Ostalo',
];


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
  String tip,
  double iznos, {
  String? kategorija,
  String? komentar,
}) async {
  final user = supabase.auth.currentUser;

  if (user == null) {
    throw Exception('Nisi prijavljen!');
  }

  await supabase.from('transakcije').insert({
    'user_id': user.id,
    'tip': tip,
    'iznos': iznos,
    'kategorija': kategorija,
    'komentar': komentar,
  });

  await ucitajTransakcije();
}





Future<void> uplatiNovac() async {
  iznosController.clear();
  komentarUplateController.clear();
  ostaloController.clear();

  String odabranaKategorija = 'Plata';
  String? greska;

  await showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          final kategorije = [
            {'naziv': 'Plata', 'ikona': Icons.work},
            {'naziv': 'Džeparac', 'ikona': Icons.wallet},
            {'naziv': 'Poklon', 'ikona': Icons.card_giftcard},
            {'naziv': 'Honorar', 'ikona': Icons.payments},
            {'naziv': 'Prodaja', 'ikona': Icons.sell},
            {'naziv': 'Povrat novca', 'ikona': Icons.replay},
            {'naziv': 'Ostalo', 'ikona': Icons.more_horiz},
          ];

          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Nova uplata',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 10, 94, 13),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                            },
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'IZNOS UPLATE',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                          letterSpacing: 1,
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextField(
                        controller: iznosController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 10, 94, 13),
                        ),
                        decoration: InputDecoration(
                          hintText: '0.00',
                          suffixText: 'KM',
                          filled: true,
                          fillColor: const Color(0xFFF3F7F3),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Odakle dolazi novac?',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: kategorije.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 90,
                        ),
                        itemBuilder: (context, index) {
                          final kategorija = kategorije[index];
                          final naziv = kategorija['naziv'] as String;
                          final ikona = kategorija['ikona'] as IconData;
                          final odabrana = odabranaKategorija == naziv;

                          return GestureDetector(
                            onTap: () {
                              setDialogState(() {
                                odabranaKategorija = naziv;
                                greska = null;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: odabrana
                                    ? const Color.fromARGB(255, 10, 94, 13)
                                    : const Color(0xFFF3F7F3),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: odabrana
                                      ? const Color.fromARGB(255, 10, 94, 13)
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    ikona,
                                    size: 25,
                                    color: odabrana
                                        ? Colors.white
                                        : const Color.fromARGB(255, 10, 94, 13),
                                  ),
                                  const SizedBox(height: 5),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    child: Text(
                                      naziv,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: odabrana
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      if (odabranaKategorija == 'Ostalo') ...[
                        const SizedBox(height: 18),
                        TextField(
                          controller: ostaloController,
                          decoration: InputDecoration(
                            hintText: 'Unesi naziv kategorije...',
                            labelText: 'Naziv kategorije',
                            filled: true,
                            fillColor: const Color(0xFFF3F7F3),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      const Text(
                        'Komentar',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextField(
                        controller: komentarUplateController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Dodaj napomenu o uplati...',
                          filled: true,
                          fillColor: const Color(0xFFF3F7F3),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      if (greska != null) ...[
                        const SizedBox(height: 15),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.red.shade300,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Colors.red.shade700,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  greska!,
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () async {
                            final iznos = double.tryParse(
                              iznosController.text.replaceAll(',', '.'),
                            );

                            if (iznos == null || iznos <= 0) {
                              setDialogState(() {
                                greska =
                                    'Neispravan unos! Unesi ispravan iznos.';
                              });
                              return;
                            }

                            final kategorija =
                                odabranaKategorija == 'Ostalo'
                                    ? ostaloController.text.trim()
                                    : odabranaKategorija;

                            if (kategorija.isEmpty) {
                              setDialogState(() {
                                greska =
                                    'Moraš unijeti naziv kategorije!';
                              });
                              return;
                            }

                            try {
                              await sacuvajTransakciju(
                                'uplata',
                                iznos,
                                kategorija: kategorija,
                                komentar:
                                    komentarUplateController.text.trim(),
                              );

                              if (!mounted) return;

                              iznosController.clear();
                              komentarUplateController.clear();
                              ostaloController.clear();

                              Navigator.pop(dialogContext);
                            } catch (e) {
                              setDialogState(() {
                                greska = 'Greška prilikom uplate: $e';
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color.fromARGB(255, 10, 94, 13),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Potvrdi uplatu',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}



 

Future<void> podigniNovac() async {
  iznosController.clear();
  komentarController.clear();
  ostaloController.clear();

  setState(() {
    odabranaKategorija = 'Hrana i piće';
  });
  String? greska;
  await showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          final kategorije = [
            {'naziv': 'Hrana i piće', 'ikona': Icons.restaurant},
            {'naziv': 'Gorivo', 'ikona': Icons.local_gas_station},
            {'naziv': 'Odjeća i obuća', 'ikona': Icons.checkroom},
            {'naziv': 'Računi', 'ikona': Icons.receipt_long},
            {'naziv': 'Zabava', 'ikona': Icons.sports_esports},
            {'naziv': 'Zdravlje', 'ikona': Icons.favorite},
            {'naziv': 'Kupovina', 'ikona': Icons.shopping_bag},
            {'naziv': 'Ostalo', 'ikona': Icons.more_horiz},
          ];

          return Dialog(
  backgroundColor: Colors.transparent,
  insetPadding: const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 24,
  ),
  child: ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: 480,
    ),
    child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
    
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Nova isplata',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 10, 94, 13),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'IZNOS ISPLATE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: iznosController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 10, 94, 13),
                      ),
                      decoration: InputDecoration(
                        hintText: '0.00',
                        suffixText: 'KM',
                        filled: true,
                        fillColor: const Color(0xFFF3F7F3),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'Za šta trošiš novac?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: kategorije.length,
                     gridDelegate:
    const SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 3,
  crossAxisSpacing: 10,
  mainAxisSpacing: 10,
  mainAxisExtent: 90,
), 
                      itemBuilder: (context, index) {
                        final kategorija = kategorije[index];
                        final naziv = kategorija['naziv'] as String;
                        final ikona = kategorija['ikona'] as IconData;

                        final odabrana =
                            odabranaKategorija == naziv;

                        return GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              odabranaKategorija = naziv;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: odabrana
                                  ? const Color.fromARGB(
                                      255, 10, 94, 13)
                                  : const Color(0xFFF3F7F3),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: odabrana
                                    ? const Color.fromARGB(
                                        255, 10, 94, 13)
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                               Icon(
                                    ikona,
                                    size: 25,
                                    color: odabrana
                                        ? Colors.white
                                        : const Color.fromARGB(255, 10, 94, 13),
                                  ),
                                const SizedBox(height: 5),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child:Text(
                                          naziv,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: odabrana ? Colors.white : Colors.black87,
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    if (odabranaKategorija == 'Ostalo') ...[
                      const SizedBox(height: 18),
                      TextField(
                        controller: ostaloController,
                        decoration: InputDecoration(
                          hintText: 'Unesi razlog...',
                          labelText: 'Razlog isplate',
                          filled: true,
                          fillColor: const Color(0xFFF3F7F3),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    const Text(
                      'Komentar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: komentarController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Dodaj napomenu o transakciji...',
                        filled: true,
                        fillColor: const Color(0xFFF3F7F3),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                      if (greska != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red.shade300),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Colors.red.shade700,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  greska!,
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () async {
                          final iznos = double.tryParse(
                            iznosController.text.replaceAll(',', '.'),
                          );

                                          if (iznos == null || iznos <= 0) {
                            setDialogState(() {
                              greska = 'Neispravan unos! Unesi ispravan iznos.';
                            });
                            return;
                          }

                          if (iznos > balans) {
                            setDialogState(() {
                              greska = 'Nemaš dovoljno novca na računu!';
                            });
                            return;
                          }
                          final razlog =
                              odabranaKategorija == 'Ostalo'
                                  ? ostaloController.text.trim()
                                  : odabranaKategorija;

                           if (razlog.isEmpty) {
                              setDialogState(() {
                                greska = 'Moraš unijeti razlog isplate!';
                              });
                              return;
                            }

                          try {
                            await sacuvajTransakciju(
                              'isplata',
                              iznos,
                              kategorija: razlog,
                              komentar: komentarController.text.trim(),
                            );

                            if (!mounted) return;

                            iznosController.clear();
                            komentarController.clear();
                            ostaloController.clear();

                            Navigator.pop(context);
                          } catch (e) {
                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Greška: $e'),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color.fromARGB(255, 10, 94, 13),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Potvrdi isplatu',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
  ),
          );
        },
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

      ),
    );
  }
}
