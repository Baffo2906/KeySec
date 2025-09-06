import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../userpreference.dart';
import 'set_user_screen.dart';
import 'password_page.dart';
import 'phishing_page.dart';
import '../rss_news_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _userName;
  File? _userPhoto;

  int _selectedIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _pageController = PageController();
  }

  Future<void> _loadUserData() async {
    final name = await UserPreferences.getUserName();
    final photoPath = await UserPreferences.getUserPhotoPath();
    setState(() {
      _userName = name;
      if (photoPath != null && File(photoPath).existsSync()) {
        _userPhoto = File(photoPath);
      } else {
        _userPhoto = null;
      }
    });
  }

  void _goToSetUser() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfilePage()),
    );
    _loadUserData();
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    _pageController.jumpToPage(index);
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossibile aprire il link")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            _userPhoto != null
                ? CircleAvatar(
                    radius: 20,
                    backgroundImage: FileImage(_userPhoto!),
                  )
                : const CircleAvatar(
                    radius: 20,
                    child: Icon(Icons.person, size: 20),
                  ),
            const SizedBox(width: 10),
            Text(
              _userName ?? 'Utente',
              style: GoogleFonts.jockeyOne(
                textStyle: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.person), onPressed: _goToSetUser),
        ],
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          // HOME
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    "👋 Ciao ${_userName ?? "utente"},\nBenvenuto nel luogo più sicuro del tuo telefono 🕶️",
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  "assets/images/security.png",
                  height: 180,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 20),
              // 🔗 Have I Been Pwned
              Card(
                color: theme.colorScheme.secondaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: const Icon(Icons.search, color: Colors.black87),
                  title: const Text("Verifica se sei stato violato"),
                  subtitle: const Text("Controlla il tuo account su Have I Been Pwned"),
                  onTap: () => _openUrl("https://haveibeenpwned.com/"),
                ),
              ),
              const SizedBox(height: 30),

              Text(
                "📰 Ultime notizie sulla cybersecurity",
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 10),

              // ✅ NEWS DA RSS
              FutureBuilder<List<Article>>(
                future: RssNewsService.fetchCyberNews(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Text('Errore: ${snapshot.error}');
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text('Nessuna news disponibile');
                  } else {
                    final articles = snapshot.data!.take(5).toList();
                    return Column(
                      children: articles.map((article) {
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: const Icon(Icons.shield),
                            title: Text(article.title),
                            subtitle: article.description != null
                                ? Text(
                                    article.description!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  )
                                : null,
                            onTap: () {
                              if (article.url != null) {
                                _openUrl(article.url!);
                              }
                            },
                          ),
                        );
                      }).toList(),
                    );
                  }
                },
              ),

              const SizedBox(height: 20),

              Card(
                color: theme.colorScheme.primaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    "💡 Consiglio del giorno: Non riutilizzare mai la stessa password su più siti.",
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
            ],
          ),

          // PASSWORDS
          const PasswordPage(),

          // PHISHING
          const PhishingPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: theme.colorScheme.primary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.vpn_key), label: 'Password'),
          BottomNavigationBarItem(icon: Icon(Icons.phishing), label: 'Phishing'),
        ],
      ),
    );
  }
}
