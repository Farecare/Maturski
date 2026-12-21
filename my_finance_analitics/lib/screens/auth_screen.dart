
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
final usernameController = TextEditingController();
final emailController = TextEditingController();
final passwordController = TextEditingController();

  bool registracija = false;
  bool ucitavanje = false;

  final supabase = Supabase.instance.client;

 
Future<void> prijava() async {
  if (registracija) {
    final username = usernameController.text.trim();

    if (username.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Korisničko ime mora imati najmanje 3 znaka.'),
        ),
      );
      return;
    }
  }

  if (emailController.text.trim().isEmpty ||
      passwordController.text.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Popuni sva obavezna polja.'),
      ),
    );
    return;
  }

  setState(() => ucitavanje = true);

  try {
    if (registracija) {
      final odgovor = await supabase.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        data: {
          'username': usernameController.text.trim(),
        },
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              odgovor.session == null
                  ? 'Registracija uspješna! Provjeri email i potvrdi račun.'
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
  usernameController.dispose();
  emailController.dispose();
  passwordController.dispose();
  super.dispose();
} 


@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: const Color(0xFFF1F8F0),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sirina = constraints.maxWidth;
          final uskiEkran = sirina < 600;
          final formaSirina =
              sirina < 480 ? sirina : 420.0;

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: Center(
                child: SizedBox(
                  width: formaSirina,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: uskiEkran ? 8 : 20,
                      vertical: 25,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // LOGO
                        Container(
                          width: 85,
                          height: 85,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(
                                255, 10, 94, 13),
                            borderRadius:
                                BorderRadius.circular(25),
                          ),
                          child: const Icon(
                            Icons.account_balance_wallet,
                            color: Colors.white,
                            size: 45,
                          ),
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'MY FINANCE ANALITICS',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(
                                255, 10, 94, 13),
                            letterSpacing: 1,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Upravljaj svojim finansijama na jednom mjestu',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: uskiEkran ? 13 : 15,
                            color: Colors.grey[700],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // LOGIN KARTICA
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(
                              uskiEkran ? 22 : 30),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withValues(alpha: 0.08),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                registracija
                                    ? 'Kreiraj račun'
                                    : 'Dobro došao!',
                                style: const TextStyle(
                                  fontSize: 27,
                                  fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(
                                      255, 10, 94, 13),
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                registracija
                                    ? 'Registruj se i počni pratiti svoje finansije.'
                                    : 'Prijavi se na svoj račun.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),

                              const SizedBox(height: 28),

if (registracija) ...[
  TextField(
    controller: usernameController,
    textCapitalization: TextCapitalization.none,
    decoration: InputDecoration(
      labelText: 'Korisničko ime',
      labelStyle: const TextStyle(
        color: Color.fromARGB(255, 10, 94, 13),
      ),
      prefixIcon: const Icon(
        Icons.person_outline,
        color: Color.fromARGB(255, 10, 94, 13),
      ),
      filled: true,
      fillColor: const Color(0xFFF7FAF6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color.fromARGB(255, 10, 94, 13),
          width: 2,
        ),
      ),
    ),
  ),
  const SizedBox(height: 18),
],


                              // EMAIL
                              TextField(
                                controller: emailController,
                                keyboardType:
                                    TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  labelText: 'Email',
                                  labelStyle: TextStyle(
                                    color: Color.fromARGB(255, 10, 94, 13),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.email_outlined,
                                    color: Color.fromARGB(
                                        255, 10, 94, 13),
                                  ),
                                  filled: true,
                                  fillColor:
                                      const Color(0xFFF7FAF6),
                                  border: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  enabledBorder:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  focusedBorder:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color.fromARGB(
                                          255, 10, 94, 13),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 18),

                              // LOZINKA
                              TextField(
                                controller: passwordController,
                                obscureText: true,
                                decoration: InputDecoration(
                                  labelStyle: TextStyle(
                                    color: Color.fromARGB(255, 10, 94, 13),
                                  ),
                                  labelText: 'Lozinka',
                                  prefixIcon: const Icon(
                                    Icons.lock_outline,
                                    color: Color.fromARGB(
                                        255, 10, 94, 13),
                                  ),
                                  filled: true,
                                  fillColor:
                                      const Color(0xFFF7FAF6),
                                  border: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  enabledBorder:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  focusedBorder:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color.fromARGB(
                                          255, 10, 94, 13),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 28),

                              // DUGME
                              SizedBox(
                                width: double.infinity,
                                height: 55,
                                child: ElevatedButton(
                                  onPressed:
                                      ucitavanje ? null : prijava,
                                  style:
                                      ElevatedButton.styleFrom(
                                    backgroundColor:
                                        const Color.fromARGB(
                                            255, 10, 94, 13),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: ucitavanje
                                      ? const SizedBox(
                                          height: 23,
                                          width: 23,
                                          child:
                                              CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(
                                          registracija
                                              ? 'Registruj se'
                                              : 'Prijavi se',
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight:
                                                FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 18),

                              // PROMJENA PRIJAVA / REGISTRACIJA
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
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color.fromARGB(
                                        255, 10, 94, 13),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 25),

                        Text(
                          'MY FINANCE ANALITICS © 2026',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}
}

