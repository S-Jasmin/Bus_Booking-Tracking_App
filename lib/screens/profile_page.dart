import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  bool isEditing = false;
  bool isLoading = true;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController userIdController = TextEditingController();

  final DatabaseReference _dbRef =
  FirebaseDatabase.instance.ref().child("users");

  final User? currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    fetchUserProfile();
  }

  /// Fetch user profile data from Firebase
  Future<void> fetchUserProfile() async {
    try {
      if (currentUser == null) {
        setState(() => isLoading = false);
        return;
      }

      final snapshot = await _dbRef.child(currentUser!.uid).get();

      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;

        nameController.text = data["name"] ?? "";
        phoneController.text = data["phone"] ?? "";
        emailController.text = data["email"] ?? currentUser!.email ?? "";
        // ✅ Corrected key name from "user_id" → "userId"
        userIdController.text = data["userId"]?.toString() ?? "N/A";
      } else {
        userIdController.text = "N/A";
      }
    } catch (e) {
      debugPrint("Error fetching user data: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading profile: $e"), behavior: SnackBarBehavior.floating),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  /// Save updated profile data to Firebase
  Future<void> saveUserProfile() async {
    if (currentUser == null) return;

    final updatedData = {
      "name": nameController.text.trim(),
      "phone": phoneController.text.trim(),
      "email": emailController.text.trim(),
      // Keep userId intact (don’t overwrite it accidentally)
      "userId": userIdController.text.trim(),
    };

    try {
      await _dbRef.child(currentUser!.uid).update(updatedData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile Updated Successfully!"), behavior: SnackBarBehavior.floating),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating profile: $e"), behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF000842);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "MY PROFILE",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.check_circle_outline : Icons.edit_note, color: Colors.white),
            onPressed: () async {
              if (isEditing) {
                await saveUserProfile();
              }
              setState(() => isEditing = !isEditing);
            },
          ),
        ],
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF000842), Color(0xFF7367F0)],
          ),
        ),
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white70))
            : SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Column(
              children: [
                const SizedBox(height: 20),
                FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: Center(
                    child: Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.white24,
                            shape: BoxShape.circle,
                          ),
                          child: const CircleAvatar(
                            radius: 65,
                            backgroundColor: Colors.white,
                            backgroundImage: AssetImage('assets/profile.png'),
                          ),
                        ),
                        if (isEditing)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(Icons.camera_alt, size: 20, color: primaryColor),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FadeInUp(
                  duration: const Duration(milliseconds: 600),
                  child: isEditing
                      ? TextField(
                    controller: nameController,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: "Full Name",
                      hintStyle: GoogleFonts.poppins(color: Colors.white38),
                      enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                      focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                    ),
                  )
                      : Text(
                    nameController.text.isEmpty ? "No Name" : nameController.text,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                // 📱 Phone
                FadeInLeft(
                  delay: const Duration(milliseconds: 200),
                  child: _buildEditableCard(
                    icon: Icons.phone_android_rounded,
                    title: "Phone Number",
                    controller: phoneController,
                    enabled: isEditing,
                  ),
                ),
                const SizedBox(height: 16),

                // ✉️ Email
                FadeInRight(
                  delay: const Duration(milliseconds: 400),
                  child: _buildEditableCard(
                    icon: Icons.email_outlined,
                    title: "Email Address",
                    controller: emailController,
                    enabled: isEditing,
                  ),
                ),
                const SizedBox(height: 16),

                // 🪪 User ID
                FadeInLeft(
                  delay: const Duration(milliseconds: 600),
                  child: _buildInfoCard(
                    icon: Icons.badge_outlined,
                    title: "User ID",
                    value: userIdController.text,
                  ),
                ),
                const SizedBox(height: 40),

                if (isEditing)
                  FadeInUp(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await saveUserProfile();
                        setState(() => isEditing = false);
                      },
                      icon: const Icon(Icons.save_rounded, color: primaryColor),
                      label: Text(
                        "SAVE CHANGES",
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: primaryColor),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        minimumSize: const Size(200, 55),
                      ),
                    ),
                  ),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditableCard({
    required IconData icon,
    required String title,
    required TextEditingController controller,
    required bool enabled,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: Colors.white70, fontSize: 13),
        ),
        subtitle: enabled
            ? TextField(
          controller: controller,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 16),
          decoration: const InputDecoration(
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
        )
            : Text(
          controller.text.isEmpty ? "Not provided" : controller.text,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: Colors.white70, fontSize: 13),
        ),
        subtitle: Text(
          value,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
