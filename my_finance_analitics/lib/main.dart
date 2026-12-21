
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main_screen.dart';

import 'screens/auth_screen.dart';
import 'screens/transactions_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/savings_screen.dart';
import 'screens/profile_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://dtcovfdkxgegeuzyzwgi.supabase.co',
    publishableKey: 'sb_publishable_eHcFIRDt8dG4Bg4EYBUXEg_20mrOzBh',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StreamBuilder<AuthState>(
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, snapshot) {
          final session =
              snapshot.data?.session ??
              Supabase.instance.client.auth.currentSession;

        if (session != null) {
  return const MainScreen();
}

          return const AuthScreen();
        },
      ),
    );
  }
}
