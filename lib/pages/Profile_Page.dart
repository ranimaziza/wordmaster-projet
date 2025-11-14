import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'quiz_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key}); // PLUS BESOIN DE PASSER L’USER

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final user = FirebaseAuth.instance.currentUser;

  Map<String, dynamic>? userData;
  bool isLoading = true;
  bool isUpdating = false;

  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final reasonController = TextEditingController();
  final usernameController = TextEditingController();

  Uint8List? _webImage;

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  // --------------------------------------------------------------------------
  // FETCH USER FIRESTORE
  // --------------------------------------------------------------------------
  Future<void> fetchUserData() async {
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      if (doc.exists) {
        userData = doc.data();

        nameController.text = userData?['firstName'] ?? '';
        lastNameController.text = userData?['lastName'] ?? '';
        emailController.text = userData?['email'] ?? '';
        reasonController.text = userData?['reason'] ?? '';
        usernameController.text = userData?['username'] ?? '';

        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching data: $e");
      setState(() => isLoading = false);
    }
  }

  // --------------------------------------------------------------------------
  // PICK IMAGE
  // --------------------------------------------------------------------------
  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() => _webImage = bytes);
      }
    } catch (e) {
      _showError("Image selection error: $e");
    }
  }

  // --------------------------------------------------------------------------
  // UPDATE PROFILE
  // --------------------------------------------------------------------------
  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isUpdating = true);

    try {
      String? imageUrl = userData?['photoUrl'];

      if (_webImage != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('user_images')
            .child('${user!.uid}.jpg');

        await ref.putData(_webImage!);
        imageUrl = await ref.getDownloadURL();
      }

      await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .update({
        'firstName': nameController.text.trim(),
        'lastName': lastNameController.text.trim(),
        'email': emailController.text.trim(),
        'reason': reasonController.text.trim(),
        'username': usernameController.text.trim(),
        'photoUrl': imageUrl ?? '',
      });

      _showSuccess("Profile updated!");

      fetchUserData();
    } catch (e) {
      _showError("Error updating profile: $e");
    } finally {
      setState(() => isUpdating = false);
    }
  }

  // --------------------------------------------------------------------------
  // RESET PASSWORD
  // --------------------------------------------------------------------------
  Future<void> _resetPassword() async {
    try {
      await FirebaseAuth.instance
          .sendPasswordResetEmail(email: user!.email!);

      _showSuccess("Password reset email sent.");
    } catch (e) {
      _showError("Error: $e");
    }
  }

  // --------------------------------------------------------------------------
  // LOGOUT
  // --------------------------------------------------------------------------
  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.pushReplacementNamed(context, '/');
    } catch (e) {
      _showError("Logout failed: $e");
    }
  }

  // --------------------------------------------------------------------------
  // MESSAGES
  // --------------------------------------------------------------------------
  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  // --------------------------------------------------------------------------
  // UI
  // --------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    if (isLoading || userData == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.green),
        ),
      );
    }

    final points = userData?['points']?.toString() ?? "0";

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.green,
        elevation: 0,
        title: const Text("My Profile", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.white),
          )
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            // ------------------------------------------------------------------
            // HEADER
            // ------------------------------------------------------------------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF58A700), Color(0xFF4B9E00)],
                ),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 55,
                      backgroundColor: Colors.white,
                      backgroundImage: _webImage != null
                          ? MemoryImage(_webImage!)
                          : (userData?['photoUrl'] != ""
                          ? NetworkImage(userData!['photoUrl'])
                          : null),
                      child: _webImage == null &&
                          (userData?['photoUrl'] == null ||
                              userData?['photoUrl'] == "")
                          ? const Icon(Icons.person, size: 45, color: Colors.green)
                          : null,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "${userData!['firstName']} ${userData!['lastName']}",
                    style: const TextStyle(
                      fontSize: 22,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    userData!['email'],
                    style: TextStyle(color: Colors.white.withOpacity(0.9)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ------------------------------------------------------------------
            // STATS
            // ------------------------------------------------------------------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _buildStatCard(points, "Points", Icons.emoji_events_rounded),
                  const SizedBox(width: 12),
                  _buildStatCard("0", "Day Streak", Icons.local_fire_department),
                  const SizedBox(width: 12),
                  _buildStatCard("0%", "Progress", Icons.trending_up),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // ------------------------------------------------------------------
            // FORM
            // ------------------------------------------------------------------
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 15,
                    color: Colors.black.withOpacity(0.05),
                  )
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildField(usernameController, "Username", Icons.person),
                    _buildField(nameController, "First Name", Icons.person),
                    _buildField(lastNameController, "Last Name", Icons.person),
                    _buildField(emailController, "Email", Icons.email),
                    _buildField(reasonController, "Learning Goal", Icons.school,
                        maxLines: 2),

                    const SizedBox(height: 20),

                    // Update
                    ElevatedButton(
                      onPressed: isUpdating ? null : _updateProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: isUpdating
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Update Profile",
                          style: TextStyle(color: Colors.white)),
                    ),

                    const SizedBox(height: 12),

                    // Reset password
                    TextButton(
                      onPressed: _resetPassword,
                      child: const Text("Reset Password",
                          style: TextStyle(color: Colors.green)),
                    )
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ------------------------------------------------------------------
            // QUIZZES + OTHER TOOLS
            // ------------------------------------------------------------------
            const Padding(
              padding: EdgeInsets.only(left: 20),
              child: Text("Quizzes",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, "/quiz"),
              child: const Text("Quiz Easy"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const QuizPage(difficulty: "medium"),
                ),
              ),
              child: const Text("Quiz Medium"),
            ),

            const SizedBox(height: 30),

            const Padding(
              padding: EdgeInsets.only(left: 20),
              child: Text("Tools",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/flashcards'),
              child: const Text("Flashcards"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/leaderboard'),
              child: const Text("Leaderboard (Top 3)"),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // HELPERS
  // --------------------------------------------------------------------------
  Widget _buildStatCard(String v, String lbl, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              blurRadius: 8,
              color: Colors.black.withOpacity(0.05),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.green),
            const SizedBox(height: 8),
            Text(v, style: const TextStyle(fontSize: 18)),
            Text(lbl, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
      TextEditingController c,
      String label,
      IconData icon, {
        int maxLines = 1,
      }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        maxLines: maxLines,
        validator: (v) => v!.isEmpty ? "Required" : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.green),
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
