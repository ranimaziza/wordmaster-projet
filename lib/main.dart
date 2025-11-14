import 'package:flutter/material.dart';
import 'pages/welcome_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/learn_page.dart';
import 'pages/choose_language_page.dart';
import 'pages/flashcard_page.dart';
import 'pages/leaderboard_page.dart';
import 'pages/quiz_page.dart';
import 'pages/profile_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomePage(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/learn': (context) => const LearnPage(),
        '/quiz': (context) => const QuizPage(),
        '/flashcards': (context) => const FlashcardPage(),
        '/leaderboard': (context) => const LeaderboardPage(),

        // ⚠️ Enlever const ici car ce n’est pas un constructeur const
        '/choose_language': (context) => ChooseLanguagePage(),

        // ⚠️ ProfilePage ne prend PAS de paramètre
        '/profile': (context) => const ProfilePage(),
      },
    );
  }
}
