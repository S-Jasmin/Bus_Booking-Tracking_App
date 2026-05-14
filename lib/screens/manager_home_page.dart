import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'manager_profile_page.dart';
import 'bus_management_dashboard.dart';
import 'drivers_phone_page.dart';
import 'track_buses_page.dart';
import 'user_management_page.dart';
import 'booked_tickets_page.dart';
import 'cancelled_tickets_page.dart';

class ManagerHomePage extends StatefulWidget {
  const ManagerHomePage({super.key});

  @override
  State<ManagerHomePage> createState() => _ManagerHomePageState();
}

class _ManagerHomePageState extends State<ManagerHomePage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'MANAGER PORTAL',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Hero(
              tag: 'bus_logo',
              child: Image.asset(
                'assets/bus_logo.png',
                height: 35,
                width: 35,
                errorBuilder: (context, error, stackTrace) => 
                  const Icon(Icons.directions_bus, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context, colorScheme),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.primary,
              colorScheme.primary.withOpacity(0.9),
              const Color(0xFF7367F0).withOpacity(0.3),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
                child: FadeInLeft(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, Admin',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'What would you like to do today?',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: 0.85,
                    children: [
                      _buildAnimatedCard(
                        index: 0,
                        icon: Icons.directions_bus_rounded,
                        label: 'BUS\nMANAGEMENT',
                        color: const Color(0xFF7367F0),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BusManagementDashboard())),
                      ),
                      _buildAnimatedCard(
                        index: 1,
                        icon: Icons.contact_phone_rounded,
                        label: 'DRIVERS\nDIRECTORY',
                        color: const Color(0xFF6366F1),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DriversPhonePage())),
                      ),
                      _buildAnimatedCard(
                        index: 2,
                        icon: Icons.people_alt_rounded,
                        label: 'USER\nREVIEWS',
                        color: const Color(0xFF4F46E5),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UserManagementPage())),
                      ),
                      _buildAnimatedCard(
                        index: 3,
                        icon: Icons.location_on_rounded,
                        label: 'TRACK\nFLEET',
                        color: const Color(0xFF4338CA),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TrackBusesPage())),
                      ),
                      _buildAnimatedCard(
                        index: 4,
                        icon: Icons.confirmation_number_rounded,
                        label: 'BOOKED\nTICKETS',
                        color: const Color(0xFF3730A3),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookedTicketsPage())),
                      ),
                      _buildAnimatedCard(
                        index: 5,
                        icon: Icons.cancel_presentation_rounded,
                        label: 'CANCELLED\nTRIPS',
                        color: const Color(0xFF312E81),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CancelledTicketsPage())),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedCard({
    required int index,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return FadeInUp(
      delay: Duration(milliseconds: 100 * index),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 40, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, ColorScheme colorScheme) {
    return Drawer(
      backgroundColor: const Color(0xFF000842),
      child: Container(
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: Colors.white.withOpacity(0.1))),
        ),
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colorScheme.primary, const Color(0xFF7367F0)],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.admin_panel_settings_rounded, size: 40, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Admin Panel',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildDrawerItem(Icons.person_rounded, 'Manager Profile', () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ManagerProfilePage()));
            }),
            _buildDrawerItem(Icons.settings_rounded, 'Settings', () {
              // Add settings page or functionality
            }),
            const Spacer(),
            _buildDrawerItem(Icons.logout_rounded, 'Logout', () {
              Navigator.popUntil(context, ModalRoute.withName('/welcome'));
            }, isLogout: true),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap, {bool isLogout = false}) {
    return ListTile(
      leading: Icon(icon, color: isLogout ? Colors.redAccent : Colors.white70),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          color: isLogout ? Colors.redAccent : Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}
