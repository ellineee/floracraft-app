import 'dart:async';

import 'package:flutter/material.dart';

import 'login_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  Timer? _timer;

  static const Color primary = Color(0xFF9B7BC2);
  static const Color darkPurple = Color(0xFF5C506B);
  static const Color grey = Color(0xFF958B9D);
  static const Color lavender = Color(0xFFE8DDF8);

  @override
  void initState() {
    super.initState();

    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/welcome.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: lavender.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(35),
                ),
                child: const Icon(
                  Icons.local_florist,
                  size: 75,
                  color: primary,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'FloraCraft',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: darkPurple,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Handmade Flowers, Made With Love.',
                style: TextStyle(
                  fontSize: 14,
                  color: grey,
                ),
              ),

              const SizedBox(height: 35),

              const CircularProgressIndicator(
                color: primary,
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}