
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Transakcije',
          style: TextStyle(
            color: Color.fromARGB(255, 10, 94, 13),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.lightGreen,
      ),

      body: ucitavanje
          ? const Center(child: CircularProgressIndicator())
          : transakcije.isEmpty
              ? const Center(
                  child: Text('Još nema transakcija.'),
                )
              : ListView.builder(
                  itemCount: transakcije.length,
                  itemBuilder: (context, index) {
                    final t = transakcije[index];

                    final uplata = t['tip'] == 'uplata';
                    final iznos =
                        (t['iznos'] as num).toDouble();

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 7,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: uplata
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          child: Icon(
                            uplata
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: uplata
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        title: Text(
                          uplata ? 'Uplata' : 'Isplata',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          formatDatum(t['created_at']),
                        ),
                        trailing: Text(
                          '${uplata ? '+' : '-'}'
                          '${iznos.toStringAsFixed(2)} KM',
                          style: TextStyle(
                            color: uplata
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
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
