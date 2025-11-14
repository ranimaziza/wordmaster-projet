// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:word_master/firebase_options.dart';
import 'package:word_master/pages/welcome_page.dart';
import 'package:word_master/pages/register_page.dart';
import 'package:word_master/pages/login_page.dart';
import 'package:word_master/pages/learn_page.dart';
import 'package:word_master/pages/choose_language_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const WordMasterApp());
}

class WordMasterApp extends StatelessWidget {
  const WordMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WordMaster',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF3F51B5)),
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomePage(),
        '/register': (context) => const RegisterPage(),
        '/login': (context) => const LoginPage(),
        '/learn': (context) => const LearnPage(),
      },
    );
  }
}
