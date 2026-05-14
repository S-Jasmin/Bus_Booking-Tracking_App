import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'admin_signin.dart';
import 'admin_signup.dart';

class AdminAuthPage extends StatelessWidget {
  const AdminAuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // Modern Gradient Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colorScheme.primary,
                  colorScheme.primary.withOpacity(0.8),
                  const Color(0xFF7367F0).withOpacity(0.2),
                ],
              ),
            ),
          ),
          
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo with Animation
                    FadeInDown(
                      duration: const Duration(milliseconds: 1000),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: Hero(
                          tag: 'bus_logo',
                          child: Image.asset(
                            'assets/bus_logo.png',
                            height: 150,
                            errorBuilder: (context, error, stackTrace) => const Icon(
                              Icons.admin_panel_settings,
                              size: 100,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Title with Animation
                    FadeInLeft(
                      child: Column(
                        children: [
                          Text(
                            'MANAGER PORTAL',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w900,
                              fontSize: 28,
                              color: Colors.white,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Welcome back, Fleet Manager',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 60),
                    
                    // Auth Buttons
                    FadeInUp(
                      delay: const Duration(milliseconds: 500),
                      child: _buildAuthButton(
                        context,
                        title: "Sign In",
                        icon: Icons.login_rounded,
                        page: const AdminSignInPage(),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    FadeInUp(
                      delay: const Duration(milliseconds: 700),
                      child: _buildAuthButton(
                        context,
                        title: "Create Account",
                        icon: Icons.person_add_rounded,
                        isSecondary: true,
                        page: const AdminSignUpPage(),
                      ),
                    ),
                    
                    const SizedBox(height: 60),
                    
                    FadeIn(
                      delay: const Duration(milliseconds: 1000),
                      child: Text(
                        "Empowering managers to streamline bus operations.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.5),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Back Button
          Positioned(
            top: 40,
            left: 20,
            child: FadeIn(
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthButton(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget page,
    bool isSecondary = false,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: isSecondary ? Colors.white.withOpacity(0.15) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          ),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isSecondary ? Colors.white : const Color(0xFF000842),
                  size: 22,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: isSecondary ? Colors.white : const Color(0xFF000842),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
