import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticating = false;
  String _message = "Autenticati per accedere";

  Future<void> _authenticate() async {
    try {
      setState(() {
        _isAuthenticating = true;
        _message = "In attesa di autenticazione...";
      });

      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Usa Face ID / Impronta o PIN per accedere',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );

      if (didAuthenticate) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        setState(() {
          _message = "Autenticazione fallita";
          _isAuthenticating = false;
        });
      }
    } catch (e) {
      setState(() {
        _message = "Errore: $e";
        _isAuthenticating = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _authenticate(); // avvia subito all’apertura
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _isAuthenticating
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_message),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _authenticate,
                    child: const Text("Riprova"),
                  ),
                ],
              ),
      ),
    );
  }
}
