
import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/transactions_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _trenutniIndex = 2;
  int _transactionsRefreshKey = 0;
    

late final List<Widget> _ekrani = [
  const TransactionsScreen(),
  const StatistikaScreen(),
  const HomeScreen(),
  const StednjaScreen(),
  const ProfilScreen(),
];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
  index: _trenutniIndex,
  children: [
    TransactionsScreen(
      key: ValueKey(_transactionsRefreshKey),
    ),
    const StatistikaScreen(),
    const HomeScreen(),
    const StednjaScreen(),
    const ProfilScreen(),
  ],
),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _trenutniIndex,
     onTap: (index) {
  setState(() {
    _trenutniIndex = index;

    if (index == 0) {
      _transactionsRefreshKey++;
    }
  });
},
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color.fromARGB(255, 10, 94, 13),
        unselectedItemColor: Colors.grey,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        showUnselectedLabels: true,

       items: const [
  BottomNavigationBarItem(
    icon: Icon(Icons.receipt_long_outlined),
    activeIcon: Icon(Icons.receipt_long),
    label: 'Transakcije',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.bar_chart_outlined),
    activeIcon: Icon(Icons.bar_chart),
    label: 'Statistika',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.home_outlined),
    activeIcon: Icon(Icons.home),
    label: 'Početna',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.savings_outlined),
    activeIcon: Icon(Icons.savings),
    label: 'Štednja',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.person_outline),
    activeIcon: Icon(Icons.person),
    label: 'Profil',
  ),
],
      ),
    );
  }
}

// STATISTIKA
class StatistikaScreen extends StatelessWidget {
  const StatistikaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistika'),
        backgroundColor: Colors.lightGreen,
      ),
      body: const Center(
        child: Text('Ovdje će biti statistika prihoda i rashoda.'),
      ),
    );
  }
}

// ŠTEDNJA
class StednjaScreen extends StatelessWidget {
  const StednjaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Štednja'),
        backgroundColor: Colors.lightGreen,
      ),
      body: const Center(
        child: Text('Ovdje će biti tvoji ciljevi štednje.'),
      ),
    );
  }
}

// PROFIL
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.lightGreen,
      ),
      body: const Center(
        child: Text('Ovdje će biti postavke korisničkog računa.'),
      ),
    );
  }
}
