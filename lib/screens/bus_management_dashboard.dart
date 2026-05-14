import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bus_tracking_app/screens/bus_management_page.dart';

class BusManagementDashboard extends StatefulWidget {
  const BusManagementDashboard({super.key});

  @override
  State<BusManagementDashboard> createState() => _BusManagementDashboardState();
}

class _BusManagementDashboardState extends State<BusManagementDashboard> {
  final DatabaseReference _busRef = FirebaseDatabase.instance.ref("buses");

  int totalBus = 0;
  int activeBus = 0;
  int inactiveBus = 0;
  int maintenanceBus = 0;
  List<Map<String, dynamic>> allBuses = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBusData();
  }

  Future<void> _fetchBusData() async {
    try {
      final snapshot = await _busRef.get();
      if (snapshot.exists) {
        final Map<dynamic, dynamic> data =
        snapshot.value as Map<dynamic, dynamic>;

        List<Map<String, dynamic>> buses = [];
        int active = 0, inactive = 0, maintenance = 0;

        data.forEach((key, value) {
          final bus = Map<String, dynamic>.from(value);

          // Normalize status value to lowercase string
          String statusValue = bus["status"].toString().toLowerCase().trim();

          buses.add({
            "id": key,
            "bus_id": bus["bus_id"],
            "bus_name": bus["bus_name"],
            "driver_name": bus["driver_name"],
            "supervisor_name": bus["supervisor_name"],
            "route": bus["route"],
            "bus_type": bus["bus_type"],
            "seat_capacity": bus["seat_capacity"].toString(),
            "registration_number": bus["registration_number"],
            "serial_number": bus["serial_number"],
            "contact_number": bus["contact_number"],
            "status": statusValue,
          });

          // Count buses by status
          if (statusValue == "active") {
            active++;
          } else if (statusValue == "inactive") {
            inactive++;
          } else if (statusValue == "maintenance") {
            maintenance++;
          }
        });

        if (mounted) {
          setState(() {
            allBuses = buses;
            totalBus = buses.length;
            activeBus = active;
            inactiveBus = inactive;
            maintenanceBus = maintenance;
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error loading bus data: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _navigateToList(String title, List<Map<String, dynamic>> buses) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BusManagementPage(buses: buses, title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'FLEET OVERVIEW',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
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
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              children: [
                _buildAnimatedStatCard(
                  index: 0,
                  title: 'Total Buses',
                  count: totalBus.toString(),
                  icon: Icons.directions_bus_rounded,
                  color: Colors.blueAccent,
                  onTap: () => _navigateToList('Total Bus', allBuses),
                ),
                _buildAnimatedStatCard(
                  index: 1,
                  title: 'Active Now',
                  count: activeBus.toString(),
                  icon: Icons.bolt_rounded,
                  color: Colors.greenAccent,
                  onTap: () => _navigateToList(
                    'Active Bus',
                    allBuses.where((bus) => bus['status'] == 'active').toList(),
                  ),
                ),
                _buildAnimatedStatCard(
                  index: 2,
                  title: 'Idle / Off',
                  count: inactiveBus.toString(),
                  icon: Icons.pause_circle_filled_rounded,
                  color: Colors.orangeAccent,
                  onTap: () => _navigateToList(
                    'Inactive Bus',
                    allBuses.where((bus) => bus['status'] == 'inactive').toList(),
                  ),
                ),
                _buildAnimatedStatCard(
                  index: 3,
                  title: 'In Service',
                  count: maintenanceBus.toString(),
                  icon: Icons.build_circle_rounded,
                  color: Colors.redAccent,
                  onTap: () => _navigateToList(
                    'Maintenance Bus',
                    allBuses.where((bus) => bus['status'] == 'maintenance').toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedStatCard({
    required int index,
    required String title,
    required String count,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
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
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 30, color: color),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    count,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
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
}
