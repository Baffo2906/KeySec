import 'dart:math';
import 'package:flutter/material.dart';

class PasswordCreatePage extends StatefulWidget {
  final Map<String, String>? existingEntry; // null = nuova, non null = modifica

  const PasswordCreatePage({super.key, this.existingEntry});

  @override
  State<PasswordCreatePage> createState() => _PasswordCreatePageState();
}

class _PasswordCreatePageState extends State<PasswordCreatePage> {
  late TextEditingController _siteController;
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  bool _obscurePassword = true;

  final Map<String, Color> colors = {
    'Blu': Colors.blue,
    'Giallo': Colors.yellow,
    'Rosso': Colors.red,
    'Verde': Colors.green,
    'Nero': Colors.black,
    'Viola': Colors.purple,
  };

  late String _selectedColorName;

  @override
  void initState() {
    super.initState();
    _siteController = TextEditingController(
      text: widget.existingEntry?['site'] ?? '',
    );
    _usernameController = TextEditingController(
      text: widget.existingEntry?['username'] ?? '',
    );
    _passwordController = TextEditingController(
      text: widget.existingEntry?['password'] ?? '',
    );

    final savedColor = widget.existingEntry?['color'];
    if (savedColor != null) {
      // Cerca il nome colore dalla stringa hex, default a Blu se non trovato
      final entry = colors.entries.firstWhere(
        (e) =>
            '#${e.value.value.toRadixString(16).substring(2).toUpperCase()}' ==
            savedColor.toUpperCase(),
        orElse: () => const MapEntry('Blu', Colors.blue),
      );
      _selectedColorName = entry.key;
    } else {
      _selectedColorName = 'Blu';
    }
  }

  @override
  void dispose() {
    _siteController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _generateRandomPassword({int length = 16}) {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%^&*()';
    final rand = Random.secure();
    return List.generate(
      length,
      (index) => chars[rand.nextInt(chars.length)],
    ).join();
  }

  void _savePassword() {
    final site = _siteController.text.trim();
    final username = _usernameController.text.trim();
    final pwd = _passwordController.text.trim();

    if (site.isEmpty || pwd.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Inserisci almeno sito e password")),
      );
      return;
    }

    final colorHex =
        '#${colors[_selectedColorName]!.value.toRadixString(16).substring(2).toUpperCase()}';

    Navigator.pop(context, {
      'site': site,
      'username': username,
      'password': pwd,
      'color': colorHex,
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingEntry == null ? "Crea Password" : "Modifica Password",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          // evita overflow con tastiera
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _siteController,
                decoration: const InputDecoration(
                  labelText: "Nome sito/app",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: "Username o Email (opzionale)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Text('Colore evidenziazione', style: theme.textTheme.labelMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children:
                    colors.entries.map((entry) {
                      final isSelected = entry.key == _selectedColorName;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColorName = entry.key;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border:
                                isSelected
                                    ? Border.all(color: Colors.black, width: 3)
                                    : null,
                          ),
                          child: CircleAvatar(
                            backgroundColor: entry.value,
                            radius: 18,
                            child:
                                isSelected
                                    ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                    )
                                    : null,
                          ),
                        ),
                      );
                    }).toList(),
              ),

              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  _passwordController.text = _generateRandomPassword();
                },
                icon: const Icon(Icons.refresh),
                label: const Text("Genera Password"),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _savePassword,
                icon: const Icon(Icons.save),
                label: const Text("Salva"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
