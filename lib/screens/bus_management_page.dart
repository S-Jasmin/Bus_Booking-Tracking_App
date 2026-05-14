import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'bus_info_page.dart';

class BusManagementPage extends StatefulWidget {
  final List<Map<String, dynamic>> buses;
  final String title;

  const BusManagementPage({
    super.key,
    required this.buses,
    required this.title,
  });

  @override
  State<BusManagementPage> createState() => _BusManagementPageState();
}

class _BusManagementPageState extends State<BusManagementPage> {
  final DatabaseReference _busRef = FirebaseDatabase.instance.ref("buses");

  List<Map<String, dynamic>> buses = [];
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
        final List<Map<String, dynamic>> loadedBuses = [];

        data.forEach((key, value) {
          final bus = Map<String, dynamic>.from(value);
          String statusValue = bus["status"].toString().toLowerCase().trim();

          loadedBuses.add({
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
        });

        if (mounted) {
          setState(() {
            if (widget.title == 'Total Bus') {
              buses = loadedBuses;
            } else {
              final statusKey = widget.title.split(' ')[0].toLowerCase();
              buses =
                  loadedBuses.where((bus) => bus['status'] == statusKey).toList();
            }
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching bus data: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          widget.title.toUpperCase(),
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
        height: double.infinity,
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
              : buses.isEmpty
                  ? Center(
                      child: Text(
                        "No buses found",
                        style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      itemCount: buses.length,
                      itemBuilder: (context, index) {
                        final bus = buses[index];
                        return FadeInRight(
                          delay: Duration(milliseconds: 100 * index),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.1)),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BusInfoPage(bus: bus),
                                  ),
                                );
                              },
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 28),
                              ),
                              title: Text(
                                bus["bus_name"] ?? "Unknown Bus",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.route_outlined, size: 14, color: Colors.white54),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          bus["route"] ?? "No route",
                                          style: GoogleFonts.poppins(color: Colors.white60, fontSize: 13),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  _buildStatusBadge(bus["status"]),
                                ],
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 18),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String? status) {
    Color color;
    switch (status?.toLowerCase()) {
      case 'active':
        color = Colors.greenAccent;
        break;
      case 'inactive':
        color = Colors.orangeAccent;
        break;
      case 'maintenance':
        color = Colors.redAccent;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.5), width: 0.5),
      ),
      child: Text(
        status?.toUpperCase() ?? "UNKNOWN",
        style: GoogleFonts.poppins(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
