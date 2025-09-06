import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PhishingPage extends StatefulWidget {
  const PhishingPage({super.key});

  @override
  State<PhishingPage> createState() => _PhishingPageState();
}

class _PhishingPageState extends State<PhishingPage> {
  final TextEditingController _urlController = TextEditingController();
  bool _isLoading = false;
  String? _result;

  Future<void> _checkUrl() async {
    final urlToCheck = _urlController.text.trim();
    if (urlToCheck.isEmpty) {
      setState(() => _result = "❌ Inserisci un link da controllare");
      return;
    }

    setState(() {
      _isLoading = true;
      _result = null;
    });

    const apiKey = "AIzaSyDnY_EdY-7dq6jWDDtgAKqnhjuYPWN8Y-Y";
    final endpoint =
        "https://safebrowsing.googleapis.com/v4/threatMatches:find?key=$apiKey";

    final body = {
      "client": {
        "clientId": "password_manager_app",
        "clientVersion": "1.0"
      },
      "threatInfo": {
        "threatTypes": [
          "MALWARE",
          "SOCIAL_ENGINEERING",
          "UNWANTED_SOFTWARE",
          "POTENTIALLY_HARMFUL_APPLICATION"
        ],
        "platformTypes": ["ANY_PLATFORM"],
        "threatEntryTypes": ["URL"],
        "threatEntries": [
          {"url": urlToCheck}
        ]
      }
    };

    try {
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {"Content-Type": "application/json"},
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data["matches"] != null) {
          setState(() => _result = "⚠️ Attenzione! Questo link è pericoloso.");
        } else {
          setState(() => _result = "✅ Il link controllato è sicuro.");
        }
      } else {
        setState(() => _result = "Errore ${response.statusCode}");
      }
    } catch (e) {
      setState(() => _result = "Errore durante il controllo: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Controllo Phishing")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                "assets/images/phishing.png",
              height: 180,
               width: double.infinity,
              fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 17),
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: "Inserisci link sospetto",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _checkUrl,
              icon: const Icon(Icons.search),
              label: const Text("Verifica"),
            ),
            const SizedBox(height: 20),
            if (_isLoading) const CircularProgressIndicator(),
            if (_result != null)
              Text(
                _result!,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: _result!.contains("✅") ? Colors.green : Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
