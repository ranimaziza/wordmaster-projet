// lib/pages/learn_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/language_api.dart';

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});

  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  List<dynamic> words = [];
  bool isLoading = true;
  String currentLangCode = 'en';

  @override
  void initState() {
    super.initState();
    loadWords();
  }

  Future<void> loadWords() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        // pas connecté : utiliser la langue par défaut
        currentLangCode = 'en';
      } else {
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (userDoc.exists) {
          final lang = userDoc.data()?['language'];
          if (lang is String && lang.isNotEmpty) currentLangCode = lang;
        }
      }

      final fetched = await LanguageApi.getWords(currentLangCode);
      setState(() {
        words = fetched;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        words = [];
      });
      // afficher erreur
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur chargement mots: $e"), backgroundColor: const Color(0xFFEF4444)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Learning Page"),
        backgroundColor: const Color(0xFF58A700),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : words.isEmpty
          ? const Center(child: Text("Aucun mot disponible"))
          : ListView.builder(
        itemCount: words.length,
        itemBuilder: (context, index) {
          final item = words[index];
          final word = item['word'] ?? '';
          final translation = item['translation'] ?? '';
          return ListTile(
            title: Text(word.toString()),
            subtitle: Text(translation.toString()),
          );
        },
      ),
    );
  }
}
