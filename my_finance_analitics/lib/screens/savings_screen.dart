
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StednjaScreen extends StatefulWidget {
  const StednjaScreen({super.key});

  @override
  State<StednjaScreen> createState() => _StednjaScreenState();
}

class _StednjaScreenState extends State<StednjaScreen> {
  static const Color zelena = Color.fromARGB(255, 10, 94, 13);
  static const Color pozadina = Color(0xFFF5F7F2);

  // PRIVREMENI PRIMJERI CILJEVA
  // Kasnije ćemo ih povezati sa Supabase bazom.
final AudioPlayer _audioPlayer = AudioPlayer();
late final SupabaseClient supabase;

final List<Map<String, dynamic>> ciljevi = [];

bool ucitavanje = true;
@override
void initState() {
  super.initState();

  supabase = Supabase.instance.client;
  ucitajCiljeve();
}

Future<void> ucitajCiljeve() async {
  try {
    final korisnik = supabase.auth.currentUser;

    if (korisnik == null) return;

    final podaci = await supabase
        .from('ciljevi_stednje')
        .select()
        .eq('user_id', korisnik.id)
        .order('created_at', ascending: true);

    if (!mounted) return;

    setState(() {
      ciljevi.clear();

      for (final podatak in podaci) {
        ciljevi.add({
          'id': podatak['id'],
          'naziv': podatak['naziv'],
          'opis': podatak['opis'] ?? '',
          'sakupljeno': (podatak['sakupljeno'] as num).toDouble(),
          'cilj': (podatak['cilj'] as num).toDouble(),
          'ikona': IconData(
            int.tryParse(podatak['ikona']?.toString() ?? '') ??
                Icons.savings_rounded.codePoint,
            fontFamily: 'MaterialIcons',
          ),
          'boja': Color(
            (podatak['boja'] as num?)?.toInt() ??
                const Color(0xFFE7F4E8).toARGB32(),
          ),
          'proslavaPrikazana':
              podatak['proslava_prikazana'] ?? false,
        });
      }

      ucitavanje = false;
    });
  } catch (e) {
    debugPrint('Greška pri učitavanju ciljeva: $e');

    if (mounted) {
      setState(() {
        ucitavanje = false;
      });
    }
  }
}

  String formatIznos(double iznos) {
    return '${iznos.toStringAsFixed(2)} KM';
  }

Future<void> dodajCilj() async {
  final nazivController = TextEditingController();
  final iznosController = TextEditingController();

  final rezultat = await showDialog<Map<String, dynamic>>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 65,
                    height: 65,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F4E8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.savings_rounded,
                      color: zelena,
                      size: 32,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Novi cilj štednje',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: zelena,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Postavi sebi cilj i kreni sa štednjom.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),

                  const SizedBox(height: 24),

                  TextField(
                    controller: nazivController,
                    maxLength: 40,
                    decoration: InputDecoration(
                      labelText: 'Naziv štednje',
                      hintText: 'Npr. Automobil',
                      prefixIcon: const Icon(
                        Icons.flag_outlined,
                        color: zelena,
                      ),
                      filled: true,
                      fillColor: pozadina,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: iznosController,
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Željeni iznos',
                      hintText: 'Npr. 3000',
                      suffixText: 'KM',
                      prefixIcon: const Icon(
                        Icons.account_balance_wallet_outlined,
                        color: zelena,
                      ),
                      filled: true,
                      fillColor: pozadina,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            foregroundColor: zelena,
                          ),
                          child: const Text('Odustani'),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final naziv =
                                nazivController.text.trim();

                            final iznos = double.tryParse(
                              iznosController.text
                                  .trim()
                                  .replaceAll(',', '.'),
                            );

                            if (naziv.isEmpty ||
                                iznos == null ||
                                !iznos.isFinite ||
                                iznos <= 0) {
                              return;
                            }

                            Navigator.pop(
                              dialogContext,
                              {
                                'naziv': naziv,
                                'cilj': iznos,
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: zelena,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 48),
                            elevation: 0,
                          ),
                          child: const Text('Kreiraj cilj'),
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
    },
  );

  nazivController.dispose();
  iznosController.dispose();

  if (rezultat == null || !mounted) return;

try {
  final korisnik = supabase.auth.currentUser;

  if (korisnik == null) return;

  final noviCilj = await supabase
      .from('ciljevi_stednje')
      .insert({
        'user_id': korisnik.id,
        'naziv': rezultat['naziv'],
        'opis': 'Moj cilj štednje',
        'sakupljeno': 0.0,
        'cilj': rezultat['cilj'],
        'ikona': Icons.savings_rounded.codePoint.toString(),
        'boja': const Color(0xFFE7F4E8).toARGB32(),
        'proslava_prikazana': false,
      })
      .select()
      .single();

  if (!mounted) return;

  setState(() {
    ciljevi.add({
      'id': noviCilj['id'],
      'naziv': noviCilj['naziv'],
      'opis': noviCilj['opis'],
      'sakupljeno': 0.0,
      'cilj': (noviCilj['cilj'] as num).toDouble(),
      'ikona': Icons.savings_rounded,
      'boja': const Color(0xFFE7F4E8),
      'proslavaPrikazana': false,
    });
  });
} catch (e) {
  debugPrint('GREŠKA SUPABASE: $e');

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Greška: $e'),
      duration: const Duration(seconds: 10),
    ),
  );
}
}
Future<void> prikaziProslavu() async {
  // Pusti zvuk proslave.
  try {
    await _audioPlayer.stop();
    await _audioPlayer.play(
      AssetSource('sounds/success.mp3'),
    );
  } catch (e) {
    debugPrint('Greška pri puštanju zvuka: $e');
  }

  if (!mounted) return;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.white,
        elevation: 12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.5, end: 1.0),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: child,
                    );
                  },
                  child: Container(
                    width: 105,
                    height: 105,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.savings_rounded,
                      size: 62,
                      color: Color.fromARGB(255, 10, 94, 13),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Čestitamo!',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 10, 94, 13),
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Uspješno si ostvario svoj cilj štednje!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 18),

                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.monetization_on_rounded,
                      color: Color(0xFFD6A52A),
                      size: 30,
                    ),
                    SizedBox(width: 12),
                    Icon(
                      Icons.savings_rounded,
                      color: Color.fromARGB(255, 10, 94, 13),
                      size: 38,
                    ),
                    SizedBox(width: 12),
                    Icon(
                      Icons.monetization_on_rounded,
                      color: Color(0xFFD6A52A),
                      size: 30,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color.fromARGB(255, 10, 94, 13),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Odlično!',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
} 

Future<void> obrisiCilj(int index) async {
  final potvrda = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                    size: 32,
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'Obrisati cilj štednje?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: zelena,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Da li želiš obrisati cilj "${ciljevi[index]['naziv']}"?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Ovu radnju nije moguće poništiti.',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, false);
                        },
                        child: const Text('Odustani'),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        child: const Text('Obriši'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  if (potvrda != true || !mounted) return;

 try {
  await supabase
      .from('ciljevi_stednje')
      .delete()
      .eq('id', ciljevi[index]['id']);

  if (!mounted) return;

  setState(() {
    ciljevi.removeAt(index);
  });
} catch (e) {
  debugPrint('Greška pri brisanju cilja: $e');

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Nije moguće obrisati cilj štednje.'),
    ),
  );

  return;
}
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 10),
            Expanded(
              child: Text('Cilj štednje je uspješno obrisan!'),
            ),
          ],
        ),
        backgroundColor: zelena,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
}



Future<void> promijeniIznos(
  int index,
  bool uplata,
) async {
  final controller = TextEditingController();

  final iznos = await showDialog<double>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: uplata
                        ? const Color(0xFFE7F4E8)
                        : const Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    uplata
                        ? Icons.add_rounded
                        : Icons.remove_rounded,
                    color: uplata ? zelena : Colors.redAccent,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  uplata ? 'Uplati novac' : 'Uzmi novac',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: zelena,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Cilj: ${ciljevi[index]['naziv']}',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: controller,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Unesi iznos',
                    suffixText: 'KM',
                    filled: true,
                    fillColor: pozadina,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: zelena,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          foregroundColor: zelena,
                        ),
                        child: const Text('Odustani'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          final vrijednost = double.tryParse(
                            controller.text
                                .trim()
                                .replaceAll(',', '.'),
                          );

                          if (vrijednost == null ||
                              !vrijednost.isFinite ||
                              vrijednost <= 0) {
                            return;
                          }

                          Navigator.pop(
                            dialogContext,
                            vrijednost,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              uplata ? zelena : Colors.redAccent,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 48),
                          elevation: 0,
                        ),
                        child: Text(
                          uplata ? 'Uplati' : 'Potvrdi',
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
    },
  );

  controller.dispose();

  if (iznos == null || !mounted) return;

  final trenutno = ciljevi[index]['sakupljeno'] as double;
  final cilj = ciljevi[index]['cilj'] as double;

  if (!uplata && iznos > trenutno) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Nema dovoljno novca u ovoj štednji.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    return;
  }

  final noviIznos = uplata
      ? trenutno + iznos
      : trenutno - iznos;

  final dostignutCilj = trenutno < cilj && noviIznos >= cilj;

  final proslavaVecPrikazana =
      ciljevi[index]['proslavaPrikazana'] == true;

final sacuvaniIznos =
    noviIznos.clamp(0.0, cilj).toDouble();

final novaProslava =
    proslavaVecPrikazana || dostignutCilj;

try {
  await supabase
      .from('ciljevi_stednje')
      .update({
        'sakupljeno': sacuvaniIznos,
        'proslava_prikazana': novaProslava,
      })
      .eq('id', ciljevi[index]['id']);

  if (!mounted) return;

  setState(() {
    ciljevi[index]['sakupljeno'] = sacuvaniIznos;
    ciljevi[index]['proslavaPrikazana'] = novaProslava;
  });
} catch (e) {
  debugPrint('Greška pri ažuriranju cilja: $e');

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Nije moguće sačuvati promjenu iznosa.'),
    ),
  );

  return;
}

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          uplata
              ? 'Novac je uspješno dodat u štednju!'
              : 'Novac je uspješno uzet iz štednje!',
        ),
        backgroundColor: zelena,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );

  if (dostignutCilj && !proslavaVecPrikazana) {
    await prikaziProslavu();
  }
}

  Widget izgradiKarticu(int index) {
    final cilj = ciljevi[index];

    final double sakupljeno = cilj['sakupljeno'];
    final double ukupniCilj = cilj['cilj'];

    final double procenat =
        (sakupljeno / ukupniCilj).clamp(0.0, 1.0);

    final int procenatTekst = (procenat * 100).round();

    final double preostalo =
        (ukupniCilj - sakupljeno).clamp(0.0, ukupniCilj);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE9EFE7),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // NAZIV I IKONICA

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cilj['naziv'],
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF202820),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      cilj['opis'],
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

             Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    IconButton(
      onPressed: () => obrisiCilj(index),
      tooltip: 'Obriši cilj',
      icon: const Icon(
        Icons.delete_outline_rounded,
        color: Colors.redAccent,
        size: 22,
      ),
    ),

    Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: cilj['boja'],
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(
        cilj['ikona'],
        color: zelena,
        size: 27,
      ),
    ),
  ],
),
            ],
          ),

          const SizedBox(height: 25),

          // IZNOSI I PROCENAT

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'UŠTEĐENO',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: Colors.black45,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      formatIznos(sakupljeno),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: zelena,
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$procenatTekst%',
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: zelena,
                    ),
                  ),

                  const Text(
                    'ostvareno',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.black45,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 13),

          // PROGRESS BAR

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: procenat,
              minHeight: 11,
              backgroundColor: const Color(0xFFEDF1EA),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color.fromARGB(255, 10, 94, 13),
              ),
            ),
          ),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Cilj: ${formatIznos(ukupniCilj)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),

              Text(
                preostalo == 0
                    ? 'Cilj ostvaren!'
                    : 'Još ${formatIznos(preostalo)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: preostalo == 0 ? zelena : Colors.black54,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // DUGMAD

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => promijeniIznos(index, true),
                  icon: const Icon(
                    Icons.add_rounded,
                    size: 19,
                  ),
                  label: const Text('Uplati'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: zelena,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(0, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => promijeniIznos(index, false),
                  icon: const Icon(
                    Icons.arrow_upward_rounded,
                    size: 18,
                  ),
                  label: const Text('Uzmi novac'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: zelena,
                    side: const BorderSide(
                      color: Color(0xFFDCE8D9),
                    ),
                    minimumSize: const Size(0, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'ŠTEDNJA',
          style: TextStyle(
            color: zelena,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.lightGreen,
      ),

      body: Container(
        color: pozadina,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 25,
              ),
              children: [
                const Text(
                  'Moji ciljevi',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF202820),
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Prati svoj napredak i približi se svojim ciljevima.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 22),

SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    onPressed: dodajCilj,
    icon: const Icon(Icons.add_rounded),
    label: const Text(
      'Napravi novi cilj',
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: zelena,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
    ),
  ),
),

const SizedBox(height: 22),

if (ucitavanje)
  const Center(
    child: Padding(
      padding: EdgeInsets.all(35),
      child: CircularProgressIndicator(
        color: zelena,
      ),
    ),
  )
else if (ciljevi.isEmpty)  Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 24,
      vertical: 38,
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(
        color: const Color(0xFFE9EFE7),
      ),
    ),
    child: Column(
      children: [
        Container(
          width: 75,
          height: 75,
          decoration: BoxDecoration(
            color: const Color(0xFFE7F4E8),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(
            Icons.savings_outlined,
            size: 38,
            color: zelena,
          ),
        ),

        const SizedBox(height: 18),

        const Text(
          'Još nemaš ciljeva štednje',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF202820),
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Kreiraj svoj prvi cilj i počni pratiti svoj napredak.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.black54,
            height: 1.5,
          ),
        ),
      ],
    ),
  )
else
  ...List.generate(
    ciljevi.length,
    (index) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: izgradiKarticu(index),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  
  }
@override
void dispose() {
  _audioPlayer.dispose();
  super.dispose();
}  
}
