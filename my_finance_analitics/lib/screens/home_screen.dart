

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'transactions_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  static const Color zelena = Color.fromARGB(255, 10, 94, 13);
  double balans = 0;
  final supabase = Supabase.instance.client;

List<Map<String, dynamic>> transakcije = [];
Map<String, dynamic>? najnaprednijiCilj;
bool ucitavanjeCilja = true;


String korisnickoIme = 'Korisnik';
bool ucitavanjeProfila = true;

@override
void initState() {
  super.initState();

  ucitajTransakcije();
  ucitajProfil();
  ucitajCiljeveStednje();
}
Future<void> ucitajProfil() async {
  final user = supabase.auth.currentUser;

  if (user == null) return;

  try {
    final profil = await supabase
        .from('profiles')
        .select('username')
        .eq('id', user.id)
        .maybeSingle();

    if (!mounted) return;

    setState(() {
      korisnickoIme = profil?['username'] ??
          user.email?.split('@').first ??
          'Korisnik';

      ucitavanjeProfila = false;
    });
  } catch (e) {
    debugPrint('Greška pri učitavanju profila: $e');

    if (!mounted) return;

    setState(() {
      korisnickoIme = user.email?.split('@').first ?? 'Korisnik';
      ucitavanjeProfila = false;
    });
  }
}
Future<void> ucitajCiljeveStednje() async {
  final user = supabase.auth.currentUser;

  if (user == null) return;

  try {
    final podaci = await supabase
        .from('ciljevi_stednje')
        .select()
        .eq('user_id', user.id);

    if (!mounted) return;

    Map<String, dynamic>? najbolji;

    for (final cilj in podaci) {
      final sakupljeno =
          (cilj['sakupljeno'] as num).toDouble();

      if (najbolji == null ||
          sakupljeno >
              (najbolji['sakupljeno'] as num).toDouble()) {
        najbolji = Map<String, dynamic>.from(cilj);
      }
    }

    setState(() {
      najnaprednijiCilj = najbolji;
      ucitavanjeCilja = false;
    });
  } catch (e) {
    debugPrint('Greška pri učitavanju ciljeva štednje: $e');

    if (!mounted) return;

    setState(() {
      ucitavanjeCilja = false;
    });
  }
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
  const zelena = Color.fromARGB(255, 10, 94, 13);
  const pozadina = Color(0xFFF5F7F2);

  return Scaffold(
    backgroundColor: pozadina,
    body: LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= 850;

        return SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1250),
              child: Padding(
                padding: EdgeInsets.all(desktop ? 32 : 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // POZDRAV I KORISNIČKO IME
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Dobro došao nazad,',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                korisnickoIme,
                                style: TextStyle(
                                  fontSize: desktop ? 28 : 23,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF202820),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7F4E8),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.person_outline_rounded,
                            color: zelena,
                            size: 27,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // KARTICA BALANSA
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(desktop ? 30 : 23),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color.fromARGB(255, 10, 94, 13),
                            Color(0xFF237B28),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: zelena.withValues(alpha: 0.16),
                            blurRadius: 22,
                            offset: const Offset(0, 9),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.account_balance_wallet_outlined,
                                color: Colors.white70,
                                size: 22,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'TRENUTNI BALANS',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  letterSpacing: 1.2,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            '${balans.toStringAsFixed(2)} KM',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: desktop ? 38 : 31,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tvoje trenutno finansijsko stanje',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // UPLATA I ISPLATA
                    Text(
                      'Brze aktivnosti',
                      style: TextStyle(
                        fontSize: desktop ? 20 : 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF202820),
                      ),
                    ),
                    const SizedBox(height: 14),

                    if (desktop)
                      Row(
                        children: [
                          Expanded(
                            child: _aktivnostKartica(
                              naslov: 'Nova uplata',
                              opis: 'Dodaj novac na svoj račun',
                              ikona: Icons.add_circle_outline_rounded,
                              boja: zelena,
                              pozadinaKartice:
                                  const Color(0xFFE7F4E8),
                              onTap: uplatiNovac,
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: _aktivnostKartica(
                              naslov: 'Nova isplata',
                              opis: 'Evidentiraj potrošnju',
                              ikona: Icons.remove_circle_outline_rounded,
                              boja: Colors.redAccent,
                              pozadinaKartice:
                                  const Color(0xFFFFEEEE),
                              onTap: podigniNovac,
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          _aktivnostKartica(
                            naslov: 'Nova uplata',
                            opis: 'Dodaj novac na svoj račun',
                            ikona: Icons.add_circle_outline_rounded,
                            boja: zelena,
                            pozadinaKartice:
                                const Color(0xFFE7F4E8),
                            onTap: uplatiNovac,
                          ),
                          const SizedBox(height: 12),
                          _aktivnostKartica(
                            naslov: 'Nova isplata',
                            opis: 'Evidentiraj potrošnju',
                            ikona: Icons.remove_circle_outline_rounded,
                            boja: Colors.redAccent,
                            pozadinaKartice:
                                const Color(0xFFFFEEEE),
                            onTap: podigniNovac,
                          ),
                        ],
                      ),

                    const SizedBox(height: 30),

                    // DONJI DIO
                    if (desktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _karticaSekcije(
                              naslov: 'Moj cilj štednje',
                              ikona: Icons.savings_outlined,
                             child: _prikaziCiljStednje(),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: _karticaSekcije(
                              naslov: 'Posljednje transakcije',
                              ikona: Icons.receipt_long_outlined,
                              child: _listaTransakcija(zelena),
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          _karticaSekcije(
                            naslov: 'Moj cilj štednje',
                            ikona: Icons.savings_outlined,
                           child: _prikaziCiljStednje(),
                          ),
                          const SizedBox(height: 18),
                          _karticaSekcije(
                            naslov: 'Posljednje transakcije',
                            ikona: Icons.receipt_long_outlined,
                            child: _listaTransakcija(zelena),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

// KARTICA ZA UPLATU I ISPLATU
Widget _aktivnostKartica({
  required String naslov,
  required String opis,
  required IconData ikona,
  required Color boja,
  required Color pozadinaKartice,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9EFE7)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: pozadinaKartice,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(ikona, color: boja, size: 25),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  naslov,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  opis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded,
              size: 16, color: boja),
        ],
      ),
    ),
  );
}

// ZAJEDNIČKA KARTICA SEKCIJE
Widget _karticaSekcije({
  required String naslov,
  required IconData ikona,
  required Widget child,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xFFE9EFE7)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(ikona, color: const Color.fromARGB(255, 10, 94, 13)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                naslov,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF202820),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        child,
      ],
    ),
  );
}
Widget _prikaziCiljStednje() {
  if (ucitavanjeCilja) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: CircularProgressIndicator(
          color: zelena,
        ),
      ),
    );
  }

  final cilj = najnaprednijiCilj;

  if (cilj == null) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Text(
          'Još nemaš ciljeva štednje.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54),
        ),
      ),
    );
  }

  final naziv = cilj['naziv']?.toString() ?? 'Moj cilj';

 final sakupljeno =
    double.tryParse(cilj['sakupljeno']?.toString() ?? '0') ?? 0.0;

final ukupno =
    double.tryParse(cilj['cilj']?.toString() ?? '0') ?? 0.0;

  final procenat =
      ukupno > 0 ? (sakupljeno / ukupno).clamp(0.0, 1.0) : 0.0;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFE7F4E8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.savings_rounded,
              color: zelena,
              size: 29,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  naziv,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tvoj najnapredniji cilj',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      const SizedBox(height: 24),

      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Ušteđeno',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
          Text(
            '${(procenat * 100).round()}%',
            style: const TextStyle(
              color: zelena,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
        ],
      ),

      const SizedBox(height: 10),

      ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: LinearProgressIndicator(
          value: procenat,
          minHeight: 11,
          backgroundColor: const Color(0xFFEDF1EA),
          valueColor: const AlwaysStoppedAnimation<Color>(
            zelena,
          ),
        ),
      ),

      const SizedBox(height: 12),

      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${sakupljeno.toStringAsFixed(2)} KM',
            style: const TextStyle(
              color: zelena,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'od ${ukupno.toStringAsFixed(2)} KM',
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    ],
  );
} 
// POSLJEDNJE TRI TRANSAKCIJE
Widget _listaTransakcija(Color zelena) {
  final posljednje = transakcije.take(3).toList();

  if (posljednje.isEmpty) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Text(
          'Još nema transakcija.',
          style: TextStyle(color: Colors.black54),
        ),
      ),
    );
  }

  return Column(
    children: posljednje.map((t) {
      final tip = t['tip']?.toString() ?? '';
      final uplata = tip == 'uplata';
      final iznos = (t['iznos'] as num?)?.toDouble() ?? 0.0;
      final kategorija =
          t['kategorija']?.toString() ?? 'Ostalo';

      return Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: uplata
                    ? const Color(0xFFE7F4E8)
                    : const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                uplata
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                color: uplata ? zelena : Colors.redAccent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kategorija,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    uplata ? 'Uplata' : 'Isplata',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${uplata ? '+' : '-'}${iznos.toStringAsFixed(2)} KM',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: uplata ? zelena : Colors.redAccent,
              ),
            ),
          ],
        ),
      );
    }).toList(),
  );
}
}