import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';

class DriversPhonePage extends StatefulWidget {
  const DriversPhonePage({super.key});

  @override
  State<DriversPhonePage> createState() => _DriversPhonePageState();
}

class _DriversPhonePageState extends State<DriversPhonePage> {
  final DatabaseReference _busRef = FirebaseDatabase.instance.ref("buses");

  List<Map<String, dynamic>> driversList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDriversData();
  }

  Future<void> _fetchDriversData() async {
    try {
      final snapshot = await _busRef.get();
      if (snapshot.exists) {
        final Map<dynamic, dynamic> data =
        snapshot.value as Map<dynamic, dynamic>;

        List<Map<String, dynamic>> fetchedDrivers = [];

        data.forEach((key, value) {
          final bus = Map<String, dynamic>.from(value);
          fetchedDrivers.add({
            "driver_name": bus["driver_name"] ?? "Unknown Driver",
            "bus_name": bus["bus_name"] ?? "Unknown Bus",
            "contact_number": bus["contact_number"] ?? "N/A",
          });
        });

        if (mounted) {
          setState(() {
            driversList = fetchedDrivers;
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching driver data: $e");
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
          "DRIVERS DIRECTORY",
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
              : driversList.isEmpty
                  ? Center(
                      child: Text(
                        "No drivers found",
                        style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      itemCount: driversList.length,
                      itemBuilder: (context, index) {
                        final driver = driversList[index];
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
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              leading: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.person_pin_rounded, color: Colors.white, size: 28),
                              ),
                              title: Text(
                                driver["driver_name"],
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.directions_bus_filled_outlined, size: 14, color: Colors.white54),
                                      const SizedBox(width: 4),
                                      Text(
                                        driver["bus_name"],
                                        style: GoogleFonts.poppins(color: Colors.white60, fontSize: 14),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.phone_outlined, size: 14, color: Colors.white54),
                                      const SizedBox(width: 4),
                                      Text(
                                        driver["contact_number"],
                                        style: GoogleFonts.poppins(color: Colors.white60, fontSize: 14),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.phone_in_talk_rounded, color: Colors.greenAccent),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text("Calling ${driver["driver_name"]}..."),
                                      behavior: SnackBarBehavior.floating,
                                      backgroundColor: colorScheme.primary,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ),
    );
  }
}
