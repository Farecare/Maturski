
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  TransactionsScreenState createState() =>
      TransactionsScreenState();
}

class TransactionsScreenState
    extends State<TransactionsScreen> {

  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> transakcije = [];
  bool ucitavanje = true;

  @override
  void initState() {
    super.initState();
    ucitajTransakcije();
  }
Future<void> osvjeziTransakcije() async {
  if (!mounted) return;

  setState(() {
    ucitavanje = true;
  });

  await ucitajTransakcije();
}
  Future<void> ucitajTransakcije() async {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    try {
      final podaci = await supabase
          .from('transakcije')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        transakcije =
            List<Map<String, dynamic>>.from(podaci);
        ucitavanje = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => ucitavanje = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Greška: $e')),
      );
    }
  }

Future<void> obrisiTransakciju(Map<String, dynamic> t) async {
  final potvrda = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.white,
        elevation: 12,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 24,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 420,
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEEEE),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Icon(
                      Icons.delete_rounded,
                      color: Color(0xFFE53935),
                      size: 39,
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Obrisati transakciju?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 10, 94, 13),
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Da li si siguran da želiš obrisati ovu transakciju?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Ovu radnju nije moguće poništiti.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 28),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, false);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor:
                                const Color.fromARGB(255, 10, 94, 13),
                            side: const BorderSide(
                              color: Color(0xFFDCE8D9),
                            ),
                            minimumSize: const Size(0, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Odustani',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE53935),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: const Size(0, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Obriši',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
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
    },
  );

  if (potvrda != true) return;

  final user = supabase.auth.currentUser;
  if (user == null) return;

  try {
    final obrisani = await supabase
        .from('transakcije')
        .delete()
        .eq('id', t['id'])
        .eq('user_id', user.id)
        .select();

    if (!mounted) return;

    if (obrisani.isNotEmpty) {
      setState(() {
        transakcije.removeWhere(
          (element) => element['id'] == t['id'],
        );
      });

     ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: const Row(
        children: [
          Icon(
            Icons.check_circle_rounded,
            color: Colors.white,
            size: 25,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Transakcija je uspješno obrisana!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: const Color.fromARGB(255, 10, 94, 13),
      behavior: SnackBarBehavior.floating,
      elevation: 5,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 16,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transakcija nije obrisana.'),
        ),
      );
    }
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Greška pri brisanju: $e'),
      ),
    );
  }
}

  String formatDatum(String datum) {
    final d = DateTime.parse(datum).toLocal();

    return '${d.day.toString().padLeft(2, '0')}.'
        '${d.month.toString().padLeft(2, '0')}.'
        '${d.year}. '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }


Widget izgradiKarticu(Map<String, dynamic> t) {
  final uplata = t['tip'] == 'uplata';
  final iznos = (t['iznos'] as num).toDouble();

  final kategorija = t['kategorija']?.toString() ?? '';
  final komentar = t['komentar']?.toString() ?? '';

  const zelena = Color.fromARGB(255, 10, 94, 13);

  return Card(
    margin: EdgeInsets.zero,
    elevation: 1,
    color: Colors.white,
    shadowColor: Colors.black12,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(
        color: Color(0xFFE8EDE6),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 18,
      ),
      child: Row(
        children: [
          // LIJEVA STRANA - IKONICA
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: uplata
                  ? const Color(0xFFE4F4E6)
                  : const Color(0xFFFFE8E6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              uplata
                  ? Icons.south_rounded
                  : Icons.north_rounded,
              color: uplata ? zelena : Colors.redAccent,
              size: 24,
            ),
          ),

          const SizedBox(width: 10),

         // IZNOS - ODMAH PORED STRELICE
Expanded(
  flex: 3,
  child: Align(
    alignment: Alignment.centerLeft,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '${uplata ? '+' : '-'}${iznos.toStringAsFixed(2)} KM',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: uplata ? zelena : Colors.redAccent,
        ),
      ),
    ),
  ),
),

const SizedBox(width: 8),

          // DESNA STRANA - DETALJI
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (kategorija.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Icon(
                        Icons.category_outlined,
                        size: 15,
                        color: Colors.black54,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          kategorija,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                                const SizedBox(width: 4),

          IconButton(
            onPressed: () => obrisiTransakciju(t),
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.redAccent,
              size: 22,
            ),
            tooltip: 'Obriši transakciju',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
          ),
                    ],
                    
                  ),

                if (komentar.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Icon(
                        Icons.chat_bubble_outline,
                        size: 14,
                        color: Colors.black54,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          komentar,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 7),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 14,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        formatDatum(t['created_at']),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'TRANSAKCIJE',
          style: TextStyle(
            color: Color.fromARGB(255, 10, 94, 13),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Color(0xFFF5F7F2),
      ),

     
body: Container(
  color: const Color(0xFFF5F7F2),
  child: ucitavanje
      ? const Center(
          child: CircularProgressIndicator(
            color: Color.fromARGB(255, 10, 94, 13),
          ),
        )
      : transakcije.isEmpty
          ? const Center(
              child: Text(
                'Još nema transakcija.',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 16,
                ),
              ),
            )
          : Center(
              child: RefreshIndicator(
  color: const Color.fromARGB(255, 10, 94, 13),
  onRefresh: osvjeziTransakcije,
  child: ListView.separated(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 20,
    ),
    itemCount: transakcije.length,
    separatorBuilder: (context, index) =>
        const SizedBox(height: 12),
    itemBuilder: (context, index) {
      final t = transakcije[index];
      return izgradiKarticu(t);
    },
  ),
),
            ),
),


);
    
    
  }
}
