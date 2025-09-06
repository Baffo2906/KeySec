import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:keysec/screens/auth_screen.dart';

//import 'screens/home_screen.dart';
//import 'screens/auth_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(seedColor: Colors.blue);

    return MaterialApp(
      title: 'Keysec',
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true, 

        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          
        ),

        textTheme: GoogleFonts.jockeyOneTextTheme(ThemeData.light().textTheme),

        
      ),
      home: const AuthScreen(),
    );
  }
}
