import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChooseLanguagePage extends StatelessWidget {
  ChooseLanguagePage({super.key});

  final List<Map<String, String>> languages = [
    {"code": "en", "name": "English"},
    {"code": "fr", "name": "Français"},
    {"code": "es", "name": "Español"},
    {"code": "de", "name": "Deutsch"},
    {"code": "it", "name": "Italiano"},
  ];

  Future<void> saveLanguage(BuildContext context, String code, String name) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Utilisateur non connecté")),
      );
      return;
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .update({
      "language": code,
      "languageName": name,
    });

    // Retour vers ProfilePage (ou autre page)
    Navigator.pushReplacementNamed(context, '/profile');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Choose your language"),
        backgroundColor: const Color(0xFF58A700),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Select a language:",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: languages.length,
                itemBuilder: (context, i) {
                  final lang = languages[i];
                  return Card(
                    child: ListTile(
                      title: Text(lang["name"]!),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => saveLanguage(
                        context,
                        lang["code"]!,
                        lang["name"]!,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
