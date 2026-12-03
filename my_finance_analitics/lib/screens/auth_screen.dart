
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool registracija = false;
  bool ucitavanje = false;

  final supabase = Supabase.instance.client;

  Future<void> prijava() async {
    setState(() => ucitavanje = true);

    try {
      if (registracija) {
        final odgovor = await supabase.auth.signUp(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                odgovor.session == null
                    ? 'Provjeri email i potvrdi registraciju.'
                    : 'Uspješna registracija!',
              ),
            ),
          );
        }
      } else {
        await supabase.auth.signInWithPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Greška: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => ucitavanje = false);
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MY FINANCE ANALITICS'),
        centerTitle: true,
        backgroundColor: Colors.lightGreen,
      ),
      body: Center(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                registracija ? 'Registracija' : 'Prijava',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 10, 94, 13),
                ),
              ),

              const SizedBox(height: 25),

              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Lozinka',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: ucitavanje ? null : prijava,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color.fromARGB(255, 10, 94, 13),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(200, 55),
                ),
                child: Text(
                  ucitavanje
                      ? 'Sačekaj...'
                      : registracija
                          ? 'Registruj se'
                          : 'Prijavi se',
                ),
              ),

              TextButton(
                onPressed: () {
                  setState(() {
                    registracija = !registracija;
                  });
                },
                child: Text(
                  registracija
                      ? 'Već imaš račun? Prijavi se'
                      : 'Nemaš račun? Registruj se',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
