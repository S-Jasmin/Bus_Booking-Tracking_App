import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';

class TrackBusesPage extends StatefulWidget {
  const TrackBusesPage({super.key});

  @override
  State<TrackBusesPage> createState() => _TrackBusesPageState();
}

class _TrackBusesPageState extends State<TrackBusesPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          "TRACK BUSES",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF000842), Color(0xFF7367F0)],
          ),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('buses').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.white70));
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                child: FadeIn(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.bus_alert_rounded, size: 80, color: Colors.white24),
                      const SizedBox(height: 16),
                      Text(
                        "No buses found in database",
                        style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              );
            }

            final buses = snapshot.data!.docs;

            return SafeArea(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                itemCount: buses.length,
                itemBuilder: (context, index) {
                  final bus = buses[index].data() as Map<String, dynamic>;
                  final busName = bus["bus_name"] ?? bus["name"] ?? "Unnamed Bus";
                  final lat = (bus["latitude"] ?? bus["lat"] ?? 0).toDouble();
                  final lng = (bus["longitude"] ?? bus["lng"] ?? 0).toDouble();
                  final busNumber = bus["bus_number"] ?? "N/A";

                  return FadeInUp(
                    delay: Duration(milliseconds: index * 100),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        leading: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.directions_bus_filled_rounded, color: Colors.white, size: 28),
                        ),
                        title: Text(
                          busName,
                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                        ),
                        subtitle: Text(
                          "Vehicle No: $busNumber",
                          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white38, size: 18),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BusMapPage(
                                busName: busName,
                                lat: lat,
                                lng: lng,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class BusMapPage extends StatelessWidget {
  final String busName;
  final double lat;
  final double lng;

  const BusMapPage({
    super.key,
    required this.busName,
    required this.lat,
    required this.lng,
  });

  @override
  Widget build(BuildContext context) {
    final LatLng busLocation = LatLng(lat, lng);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          "LIVE TRACKING",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: busLocation,
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: "com.example.bus_tracking_app",
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: busLocation,
                    width: 80,
                    height: 80,
                    child: FadeInDown(
                      child: const Column(
                        children: [
                          Icon(Icons.directions_bus_rounded, color: Colors.blue, size: 40),
                          Icon(Icons.arrow_drop_down, color: Colors.blue),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: FadeInUp(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: const Color(0xFF7367F0).withOpacity(0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.my_location_rounded, color: Color(0xFF7367F0)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(busName, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF000842))),
                          Text("Live updating every 5 seconds", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.wifi_tethering_rounded, color: Colors.green),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
