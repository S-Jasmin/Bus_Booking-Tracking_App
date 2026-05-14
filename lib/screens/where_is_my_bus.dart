import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'profile_page.dart';
import 'bus_booking_page.dart';

class WhereIsMyBusPage extends StatefulWidget {
  final String userEmail;
  final String userName;
  final String userPhone;
  final int userId;
  const WhereIsMyBusPage({
    super.key,
    required this.userEmail,
    required this.userName,
    required this.userPhone,
    required this.userId,
  });

  @override
  State<WhereIsMyBusPage> createState() => _WhereIsMyBusPageState();
}

class _WhereIsMyBusPageState extends State<WhereIsMyBusPage> {
  bool _isDarkMode = false;
  // Removed manual _animate as we'll use animate_do

  final DatabaseReference _busRef = FirebaseDatabase.instance.ref("buses");
  final DatabaseReference _bookingRef = FirebaseDatabase.instance.ref("bookings");

  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();

  String? _selectedBusType = "All";

  List<String> allStops = [];
  List<Map<String, dynamic>> availableBuses = [];
  List<Map<String, dynamic>> bookedBuses = [];

  bool isStopsLoading = true;
  bool isLoading = false;
  bool isBookingLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStops();
    _fetchBookedBuses();
  }

  /// Fetch booked buses for this user
  Future<void> _fetchBookedBuses() async {
    setState(() => isBookingLoading = true);

    try {
      String userKey = widget.userEmail.replaceAll('.', '_');
      final snapshot = await _bookingRef.child(userKey).get();

      if (snapshot.exists && snapshot.value != null) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        final List<Map<String, dynamic>> userBookings = [];

        data.forEach((bookingKey, bookingData) {
          if (bookingData is Map) {
            final booking = Map<String, dynamic>.from(bookingData);
            userBookings.add({
              "booking_id": bookingKey,
              "bus_name": booking["bus_name"] ?? "Unknown Bus",
              "bus_number": booking["bus_number"] ?? "",
              "bus_type": booking["bus_type"] ?? "",
              "from": booking["from"] ?? "",
              "to": booking["to"] ?? "",
              "date": booking["date"] ?? "N/A",
              "seats": booking["seats"] ?? "0",
              "total_price": booking["total_price"] ?? "0",
              "departure_time": booking["departure_time"] ?? "",
              "arrival_time": booking["arrival_time"] ?? "",
              "booking_time": booking["booking_time"] ?? "",
              "status": booking["status"] ?? "Confirmed",
            });
          }
        });

        userBookings.sort((a, b) {
          try {
            final dateA = DateTime.tryParse(a["date"].toString()) ?? DateTime(2000);
            final dateB = DateTime.tryParse(b["date"].toString()) ?? DateTime(2000);
            return dateA.compareTo(dateB);
          } catch (e) {
            return 0;
          }
        });

        setState(() {
          bookedBuses = userBookings;
          isBookingLoading = false;
        });
      } else {
        setState(() {
          bookedBuses = [];
          isBookingLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        bookedBuses = [];
        isBookingLoading = false;
      });
    }
  }

  /// Fetch all stops from Firebase
  Future<void> _fetchStops() async {
    try {
      final snapshot = await _busRef.get();
      if (snapshot.exists && snapshot.value != null) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        final Set<String> stops = {};

        for (var busEntry in data.entries) {
          final bus = Map<String, dynamic>.from(busEntry.value);
          if (bus["source"] != null) stops.add(bus["source"].toString());
          if (bus["destination"] != null) stops.add(bus["destination"].toString());
          if (bus["stops"] != null) {
            for (var stop in List.from(bus["stops"])) {
              stops.add(stop.toString());
            }
          }
        }

        setState(() {
          allStops = stops.toList()..sort();
          isStopsLoading = false;
        });
      } else {
        setState(() => isStopsLoading = false);
      }
    } catch (e) {
      setState(() => isStopsLoading = false);
    }
  }

  /// Fetch buses based on from, to, and type
  Future<void> _findBus() async {
    final from = _fromController.text.trim().toLowerCase();
    final to = _toController.text.trim().toLowerCase();
    final selectedBusType = _selectedBusType ?? 'All';

    if (from.isEmpty || to.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please select From and To", style: GoogleFonts.poppins()),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
      availableBuses.clear();
    });

    try {
      final snapshot = await _busRef.get();

      if (!snapshot.exists || snapshot.value == null) {
        setState(() {
          availableBuses = [];
          isLoading = false;
        });
        return;
      }

      final data = Map<String, dynamic>.from(snapshot.value as Map);
      List<Map<String, dynamic>> directBuses = [];
      List<Map<String, dynamic>> altResults = [];
      Set<String> midPoints = {};

      data.forEach((key, value) {
        final bus = Map<String, dynamic>.from(value);
        final source = (bus["source"] ?? "").toString().toLowerCase();
        final destination = (bus["destination"] ?? "").toString().toLowerCase();
        final stops = (bus["stops"] ?? [])
            .cast<dynamic>()
            .map((s) => s.toString().toLowerCase())
            .toList();

        final route = [source, ...stops, destination];
        final busType = (bus["bus_type"] ?? "All").toString();

        if (route.contains(from) &&
            route.contains(to) &&
            (selectedBusType == 'All' || busType == selectedBusType)) {
          int i1 = route.indexOf(from);
          int i2 = route.indexOf(to);
          if (i1 < i2) directBuses.add(bus);
        }
      });

      if (directBuses.isNotEmpty) {
        setState(() {
          availableBuses = directBuses;
          isLoading = false;
        });
        return;
      }

      // Logic for midpoints (kept from original)
      data.forEach((key, value) {
        final bus = Map<String, dynamic>.from(value);
        final route = [
          (bus["source"] ?? "").toString().toLowerCase(),
          ...(bus["stops"] ?? []).map((s) => s.toString().toLowerCase()),
          (bus["destination"] ?? "").toString().toLowerCase()
        ];
        if (route.contains(from)) {
          int fromIndex = route.indexOf(from);
          for (int i = fromIndex + 1; i < route.length; i++) {
            midPoints.add(route[i]);
          }
        }
      });

      for (String mid in midPoints) {
        List<Map<String, dynamic>> part1 = [];
        List<Map<String, dynamic>> part2 = [];
        data.forEach((key, value) {
          final bus = Map<String, dynamic>.from(value);
          final route = [
            (bus["source"] ?? "").toString().toLowerCase(),
            ...(bus["stops"] ?? []).map((s) => s.toString().toLowerCase()),
            (bus["destination"] ?? "").toString().toLowerCase()
          ];
          final busType = (bus["bus_type"] ?? "All").toString();
          if (route.contains(from) && route.contains(mid) && (selectedBusType == 'All' || busType == selectedBusType)) {
            int i1 = route.indexOf(from);
            int i2 = route.indexOf(mid);
            if (i1 < i2) part1.add(bus);
          }
          if (route.contains(mid) && route.contains(to) && (selectedBusType == 'All' || busType == selectedBusType)) {
            int i1 = route.indexOf(mid);
            int i2 = route.indexOf(to);
            if (i1 < i2) part2.add(bus);
          }
        });
        if (part1.isNotEmpty && part2.isNotEmpty) {
          altResults.add({"mid": mid, "first": part1, "second": part2});
        }
      }

      if (altResults.isNotEmpty) {
        List<Map<String, dynamic>> finalList = [];
        for (var alt in altResults) {
          finalList.add({
            "bus_name": "ALT: ${from.toUpperCase()} → ${alt['mid'].toString().toUpperCase()}",
            "source": from,
            "destination": alt['mid'],
            "is_alt_header": true,
          });
          for (var b in alt["first"]) finalList.add(b);
          finalList.add({
            "bus_name": "ALT: ${alt['mid'].toString().toUpperCase()} → ${to.toUpperCase()}",
            "source": alt['mid'],
            "destination": to,
            "is_alt_header": true,
          });
          for (var b in alt["second"]) finalList.add(b);
        }
        setState(() {
          availableBuses = finalList;
          isLoading = false;
        });
        return;
      }

      setState(() {
        availableBuses = [];
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          "BUS TRACKER",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 28),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
            icon: Icon(
              _isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: _buildDrawer(context),
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _isDarkMode 
                  ? [const Color(0xFF1A1A2E), const Color(0xFF16213E), const Color(0xFF0F3460)]
                  : [colorScheme.primary, colorScheme.primary.withOpacity(0.85), colorScheme.surface],
              ),
            ),
          ),
          
          SafeArea(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final isDark = _isDarkMode;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF1A1A2E) : Colors.white,
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary],
              ),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.userName,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Premium User',
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _drawerItem(Icons.person_outline, 'My Profile', () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const UserProfilePage()));
          }, textColor),
          _drawerItem(Icons.history_rounded, 'Booking History', () => Navigator.pop(context), textColor),
          _drawerItem(Icons.settings_outlined, 'Settings', () => Navigator.pop(context), textColor),
          const Spacer(),
          const Divider(),
          _drawerItem(Icons.logout_rounded, 'Logout', () {
            Navigator.popUntil(context, (route) => route.isFirst);
          }, Colors.redAccent),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap, Color color) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: GoogleFonts.poppins(color: color, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
    );
  }

  Widget _buildBody(BuildContext context) {
    return Column(
      children: [
        // Top Search Section
        FadeInDown(
          duration: const Duration(milliseconds: 800),
          child: _buildSearchCard(),
        ),
        
        // Main Content Area (Horizontal Scroll for sections)
        Expanded(
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            physics: const BouncingScrollPhysics(),
            children: [
              // Available Buses Section
              FadeInLeft(
                delay: const Duration(milliseconds: 200),
                child: _buildSection(
                  title: 'Available Routes',
                  icon: Icons.route_rounded,
                  child: _buildAvailableBusesList(),
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Booked Buses Section
              FadeInRight(
                delay: const Duration(milliseconds: 400),
                child: _buildSection(
                  title: 'My Bookings',
                  icon: Icons.confirmation_number_outlined,
                  child: _buildBookedBusesList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchCard() {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _buildStopDropdown("From", _fromController)),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.swap_horiz_rounded, color: Colors.grey),
                ),
                Expanded(child: _buildStopDropdown("To", _toController)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: "Bus Type",
                      prefixIcon: Icon(Icons.bus_alert_rounded),
                    ),
                    value: _selectedBusType,
                    items: const [
                      DropdownMenuItem(value: "All", child: Text("All Type")),
                      DropdownMenuItem(value: "AC", child: Text("AC Bus")),
                      DropdownMenuItem(value: "Non AC", child: Text("Non AC")),
                    ],
                    onChanged: (value) => setState(() => _selectedBusType = value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _findBus,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text("SEARCH BUSES", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStopDropdown(String label, TextEditingController controller) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(label == "From" ? Icons.location_on_outlined : Icons.location_searching_rounded),
      ),
      value: controller.text.isEmpty ? null : controller.text,
      items: allStops.map((stop) => DropdownMenuItem(value: stop, child: Text(stop))).toList(),
      onChanged: (value) => setState(() => controller.text = value ?? ''),
    );
  }

  Widget _buildSection({required String title, required IconData icon, required Widget child}) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      decoration: BoxDecoration(
        color: _isDarkMode ? Colors.black26 : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            child: Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildAvailableBusesList() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (availableBuses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 60, color: Colors.grey.withOpacity(0.5)),
            const SizedBox(height: 12),
            Text("Find your route above", style: GoogleFonts.poppins(color: Colors.grey)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: availableBuses.length,
      itemBuilder: (context, index) => _busTile(availableBuses[index], _isDarkMode ? Colors.white : Colors.black87),
    );
  }

  Widget _buildBookedBusesList() {
    if (isBookingLoading) return const Center(child: CircularProgressIndicator());
    if (bookedBuses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.confirmation_number_outlined, size: 60, color: Colors.grey.withOpacity(0.5)),
            const SizedBox(height: 12),
            Text("No bookings yet", style: GoogleFonts.poppins(color: Colors.grey)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: bookedBuses.length,
      itemBuilder: (context, index) {
        final booking = bookedBuses[index];
        return _bookingTile(
          busName: booking["bus_name"] ?? "Unknown Bus",
          busNumber: booking["bus_number"] ?? "",
          date: booking["date"] ?? "N/A",
          from: booking["from"] ?? "",
          to: booking["to"] ?? "",
          seats: booking["seats"] ?? "0",
          departureTime: booking["departure_time"] ?? "",
          status: booking["status"] ?? "Confirmed",
          textColor: _isDarkMode ? Colors.white : Colors.black87,
        );
      },
    );
  }

  Widget _busTile(Map<String, dynamic> bus, Color textColor) {
    if (bus["is_alt_header"] == true) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Text(
          bus["bus_name"],
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.secondary,
            fontSize: 14,
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    bus["bus_name"] ?? "Unknown Bus",
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "₹${bus["seat_price"]}",
                    style: GoogleFonts.poppins(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.schedule, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  "${bus["departure_time"]} - ${bus["arrival_time"]}",
                  style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 12),
                ),
                const Spacer(),
                Text(
                  bus["bus_type"] ?? "",
                  style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${bus["seat_capacity"]} Seats left",
                  style: GoogleFonts.poppins(color: Colors.orange[800], fontSize: 12, fontWeight: FontWeight.w500),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => BusBookingPage(bus: bus, userEmail: widget.userEmail)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    minimumSize: const Size(80, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text("VIEW", style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bookingTile({
    required String busName,
    required String busNumber,
    required String date,
    required String from,
    required String to,
    required String seats,
    required String departureTime,
    required String status,
    required Color textColor,
  }) {
    String formattedDate = date;
    try {
      final DateTime parsedDate = DateTime.parse(date);
      formattedDate = "${parsedDate.day}/${parsedDate.month}/${parsedDate.year}";
    } catch (e) {}

    Color statusColor = Colors.green;
    if (status.toLowerCase().contains("pending")) statusColor = Colors.orange;
    else if (status.toLowerCase().contains("cancelled")) statusColor = Colors.red;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    busName,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: GoogleFonts.poppins(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.redAccent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "$from → $to",
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: Colors.blueAccent),
                const SizedBox(width: 8),
                Text(formattedDate, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
                const SizedBox(width: 16),
                const Icon(Icons.access_time, size: 14, color: Colors.blueAccent),
                const SizedBox(width: 8),
                Text(departureTime.isNotEmpty ? departureTime : "20:30", style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _cancelBooking(busName, from, to, date, seats, departureTime),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: Text("CANCEL", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TrackBusPage(booking: {
                          "bus_name": busName,
                          "bus_number": busNumber,
                          "from": from,
                          "to": to,
                          "date": date,
                          "seats": seats,
                          "departure_time": departureTime.isNotEmpty ? departureTime : "20:30",
                          "status": status,
                        }),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF000842),
                    minimumSize: const Size(100, 36),
                  ),
                  child: Text("TRACK", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _cancelBooking(String busName, String from, String to, String date, String seats, String departureTime) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Cancel Booking", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to cancel this booking?", style: GoogleFonts.poppins()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("No")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Yes")),
        ],
      ),
    ) ?? false;

    if (confirm) {
      try {
        String userKey = widget.userEmail.replaceAll('.', '_');
        
        // Find the booking ID
        final bookingRef = FirebaseDatabase.instance.ref("bookings/$userKey");
        final snapshot = await bookingRef.get();
        if (snapshot.exists && snapshot.value != null) {
          final data = Map<String, dynamic>.from(snapshot.value as Map);
          for (var entry in data.entries) {
            final b = Map<String, dynamic>.from(entry.value);
            if (b["bus_name"] == busName && b["date"] == date && b["from"] == from && b["to"] == to) {
              
              // Save to cancelled tickets
              final cancelRef = FirebaseDatabase.instance.ref("cancel_tickets/$userKey");
              await cancelRef.push().set({
                "user_name": widget.userName,
                "phone": widget.userPhone,
                "bus_name": busName,
                "from": from,
                "to": to,
                "date": date,
                "seats": seats,
                "departure_time": departureTime,
                "status": "Cancelled",
                "cancel_time": DateTime.now().toString(),
              });

              // Remove original booking
              await bookingRef.child(entry.key).remove();
            }
          }
        }
        _fetchBookedBuses();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Booking cancelled successfully", style: GoogleFonts.poppins()), backgroundColor: Colors.green, behavior: SnackBarBehavior.floating),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e", style: GoogleFonts.poppins()), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
        );
      }
    }
  }
}

// TrackBusPage with modern design
class TrackBusPage extends StatefulWidget {
  final Map<String, dynamic> booking;
  const TrackBusPage({super.key, required this.booking});

  @override
  State<TrackBusPage> createState() => _TrackBusPageState();
}

class _TrackBusPageState extends State<TrackBusPage> {
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  Widget build(BuildContext context) {
    final LatLng currentLocation = LatLng(21.5000, 85.0000);
    final LatLng bhubaneswar = LatLng(20.2961, 85.8245);
    final LatLng rourkela = LatLng(22.2604, 84.8536);

    String formattedDate = widget.booking["date"];
    try {
      final DateTime parsedDate = DateTime.parse(widget.booking["date"]);
      formattedDate = "${parsedDate.day}/${parsedDate.month}/${parsedDate.year}";
    } catch (_) {}

    return Scaffold(
      appBar: AppBar(
        title: Text("TRACKING BUS", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: const Color(0xFF000842),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildInfoCard(formattedDate),
          Expanded(child: _buildMap(bhubaneswar, currentLocation, rourkela)),
          _buildStatusBar(),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String date) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.booking["bus_name"], style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF000842))),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.route, size: 16, color: Colors.blueAccent),
              const SizedBox(width: 8),
              Text("${widget.booking["from"]} → ${widget.booking["to"]}", style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700])),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.event_seat, size: 16, color: Colors.orange),
              const SizedBox(width: 8),
              Text("Seats: ${widget.booking["seats"]} | Date: $date", style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMap(LatLng source, LatLng current, LatLng dest) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(initialCenter: current, initialZoom: 7),
      children: [
        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
        PolylineLayer(
          polylines: [Polyline(points: [source, current, dest], strokeWidth: 4, color: Colors.blueAccent)],
        ),
        MarkerLayer(
          markers: [
            Marker(point: source, child: const Icon(Icons.location_on, color: Colors.green, size: 30)),
            Marker(point: current, child: const Icon(Icons.directions_bus, color: Colors.blue, size: 35)),
            Marker(point: dest, child: const Icon(Icons.location_on, color: Colors.red, size: 30)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatusItem(Icons.location_on, "Source", Colors.green),
          _buildStatusItem(Icons.directions_bus, "In Transit", Colors.blue),
          _buildStatusItem(Icons.flag, "End", Colors.red),
        ],
      ),
    );
  }

  Widget _buildStatusItem(IconData icon, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: color)),
      ],
    );
  }
}