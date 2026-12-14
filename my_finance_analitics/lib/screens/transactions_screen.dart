
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState
    extends State<TransactionsScreen> {

  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> transakcije = [];
  bool ucitavanje = true;

  @override
  void initState() {
    super.initState();
    ucitajTransakcije();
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
                if (!uplata && kategorija.isNotEmpty)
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
        backgroundColor: Colors.lightGreen,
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
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 850,
                ),
                child: ListView.separated(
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

                bottomNavigationBar: BottomNavigationBar(
  type: BottomNavigationBarType.fixed,
  currentIndex: 0,
  selectedItemColor: Colors.lightGreen,
  unselectedItemColor: Colors.grey,

  onTap: (index) {
    if (index == 2) {
      Navigator.pop(context);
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
);
    
    
  }
}
