// lib/pages/choose_language_page.dart
import 'package:flutter/material.dart';

class ChooseLanguagePage extends StatelessWidget {
  ChooseLanguagePage({super.key});

  final List<Map<String, String>> languages = [
    {"name": "English", "code": "en"},
    {"name": "Français", "code": "fr"},
    {"name": "Español", "code": "es"},
    {"name": "Deutsch", "code": "de"},
    {"name": "Italiano", "code": "it"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF58A700),
      appBar: AppBar(
        backgroundColor: const Color(0xFF58A700),
        elevation: 0,
        title: const Text("Choose your language", style: TextStyle(color: Colors.white)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: languages.length,
        itemBuilder: (context, index) {
          final lang = languages[index];
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              title: Text(lang["name"]!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(lang["code"]!),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
              onTap: () {
                Navigator.pop(context, lang); // retourne {"name":..., "code":...}
              },
            ),
          );
        },
      ),
    );
  }
}
