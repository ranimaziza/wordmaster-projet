import 'dart:typed_data';
import 'package:flutter/material.dart';
import "package:firebase_auth/firebase_auth.dart";
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

import 'profile_page.dart';
import 'choose_language_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

String hashPassword(String password) {
  var bytes = utf8.encode(password);
  var digest = sha256.convert(bytes);
  return digest.toString();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _auth = FirebaseAuth.instance;

  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final reasonController = TextEditingController();

  Uint8List? _webImage;

  String selectedLevel = "Beginner";

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: '550162301489-scf5soje1puqmc249hdi7tqssucq8gpu.apps.googleusercontent.com',
    scopes: ['email', 'profile'],
  );

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _webImage = bytes;
      });
    }
  }

  // 🔥 REGISTER + CHOIX DE LANGUE
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match"), backgroundColor: Color(0xFFEF4444)),
      );
      return;
    }

    try {
      setState(() => _isLoading = true);

      // 1️⃣ Create user Auth
      final userCred = await _auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      // 2️⃣ Upload image
      String? imageUrl;
      if (_webImage != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('user_images')
            .child('${userCred.user!.uid}.jpg');
        await ref.putData(_webImage!);
        imageUrl = await ref.getDownloadURL();
      }

      // 3️⃣ Ask language AFTER register
      final langSelected = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ChooseLanguagePage()),
      );

      if (langSelected == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please choose a language"), backgroundColor: Color(0xFFEF4444)),
        );
        return;
      }

      final String languageName = langSelected["name"];
      final String languageCode = langSelected["code"];

      print("🔥 LANGUAGE CHOSEN: $languageName ($languageCode)");

      String hashedPassword = hashPassword(passwordController.text.trim());

      // 4️⃣ Save user Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCred.user!.uid)
          .set({
        'firstName': nameController.text.trim(),
        'lastName': lastNameController.text.trim(),
        'email': emailController.text.trim(),
        'photoUrl': imageUrl ?? '',
        'languageName': languageName,
        'language': languageCode,
        'level': selectedLevel,
        'reason': reasonController.text.trim(),
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
        'modpass': hashedPassword,
        'configmodpass': true,
      });

      // 5️⃣ Success → profile
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ProfilePage(user: userCred.user!)),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: const Color(0xFFEF4444)),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF58A700),
      appBar: AppBar(
        backgroundColor: const Color(0xFF58A700),
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context)),
        title: const Text("Create Account",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20)),
        centerTitle: true,
      ),

      // =======================
      // TON UI ORIGINAL 🔽
      // =======================

      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 120,
              color: const Color(0xFF58A700),
              child: Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    backgroundImage:
                    _webImage != null ? MemoryImage(_webImage!) : null,
                    child: _webImage == null
                        ? const Icon(Icons.person_add, size: 40, color: Color(0xFF58A700))
                        : null,
                  ),
                ),
              ),
            ),

            Expanded(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [

                        _input(nameController, "First Name"),
                        _input(lastNameController, "Last Name"),
                        _input(emailController, "Email"),

                        _password(passwordController, "Password", true),
                        _password(confirmPasswordController, "Confirm Password", false),

                        const SizedBox(height: 16),

                        // LEVEL
                        DropdownButtonFormField(
                          value: selectedLevel,
                          decoration: _decor("Level"),
                          items: ["Beginner", "Intermediate", "Advanced"]
                              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) => setState(() => selectedLevel = v!),
                        ),

                        const SizedBox(height: 16),

                        _input(reasonController, "Why do you want to learn?", maxLines: 2),

                        const SizedBox(height: 32),

                        // REGISTER BUTTON
                        Container(
                          height: 54,
                          width: double.infinity,
                          decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                  colors: [Color(0xFF87D300), Color(0xFF58A700)]),
                              borderRadius: BorderRadius.circular(14)),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _isLoading ? null : _register,
                              child: Center(
                                child: _isLoading
                                    ? const CircularProgressIndicator(color: Colors.white)
                                    : const Text("CREATE ACCOUNT",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16)),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // UI Components
  Widget _input(TextEditingController c, String label,
      {int maxLines = 1}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        maxLines: maxLines,
        validator: (v) => v!.isEmpty ? "Required" : null,
        decoration: _decor(label),
      ),
    );
  }

  Widget _password(TextEditingController c, String label, bool first) {
    bool obscure = first ? _obscurePassword : _obscureConfirmPassword;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        obscureText: obscure,
        validator: (v) => v!.isEmpty ? "Required" : null,
        decoration: _decor(label).copyWith(
          suffixIcon: IconButton(
            icon: Icon(
                obscure ? Icons.visibility_off : Icons.visibility,
                color: const Color(0xFF64748B)),
            onPressed: () {
              setState(() {
                if (first) {
                  _obscurePassword = !_obscurePassword;
                } else {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                }
              });
            },
          ),
        ),
      ),
    );
  }

  InputDecoration _decor(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}
