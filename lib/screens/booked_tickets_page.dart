import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';

class BookedTicketsPage extends StatefulWidget {
  const BookedTicketsPage({super.key});

  @override
  State<BookedTicketsPage> createState() => _BookedTicketsPageState();
}

class _BookedTicketsPageState extends State<BookedTicketsPage> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child("bookings");
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> allBookings = [];

  @override
  void initState() {
    super.initState();
    fetchBookedTickets();
  }

  /// Fetch all booked tickets from Firebase and sort by date (latest first)
  Future<void> fetchBookedTickets() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      allBookings.clear();
    });

    try {
      final snapshot = await _dbRef.get();

      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        int sl = 1;

        data.forEach((userKey, userBookings) {
          if (userBookings is Map) {
            userBookings.forEach((bookingKey, bookingData) {
              if (bookingData is Map) {
                allBookings.add({
                  "sl": sl++,
                  "user_name": bookingData["user_name"] ?? "",
                  "phone": bookingData["phone"] ?? "",
                  "bus_name": bookingData["bus_name"] ?? "",
                  "date": bookingData["date"] ?? "",
                  "from": bookingData["from"] ?? "",
                  "to": bookingData["to"] ?? "",
                  "seats": bookingData["seats"] ?? "",
                  "total_amount": bookingData["total_amount"] ?? 0,
                  "bus_number": bookingData["bus_number"] ?? "N/A",
                });
              }
            });
          }
        });

        // Sort by date (newest first)
        allBookings.sort((a, b) {
          final dateA = DateTime.tryParse(a["date"].toString()) ?? DateTime(1900);
          final dateB = DateTime.tryParse(b["date"].toString()) ?? DateTime(1900);
          return dateB.compareTo(dateA);
        });

        setState(() => isLoading = false);
      } else {
        setState(() {
          isLoading = false;
          errorMessage = "No booking data found.";
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = "Error fetching data: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('ALL BOOKINGS',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: fetchBookedTickets,
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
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
            : errorMessage != null
            ? _buildEmptyState(errorMessage!, Icons.error_outline, Colors.redAccent)
            : allBookings.isEmpty
            ? _buildEmptyState("No booked tickets found.", Icons.confirmation_number_outlined, Colors.white60)
            : SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            itemCount: allBookings.length,
            itemBuilder: (context, index) {
              final b = allBookings[index];
              return FadeInUp(
                delay: Duration(milliseconds: index * 100),
                child: _ticketCard(b),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon, Color color) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: color),
          const SizedBox(height: 16),
          Text(
            message,
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _ticketCard(Map<String, dynamic> b) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF000842),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(b["bus_name"], style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                  child: Text(b["bus_number"], style: GoogleFonts.poppins(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _infoItem("FROM", b["from"]),
                    const Icon(Icons.arrow_forward_rounded, color: Colors.blueGrey, size: 20),
                    _infoItem("TO", b["to"], crossAxisAlignment: CrossAxisAlignment.end),
                  ],
                ),
                const Divider(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _detailItem(Icons.calendar_today_rounded, "DATE", b["date"]),
                    _detailItem(Icons.airline_seat_recline_normal_rounded, "SEATS", b["seats"]),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _detailItem(Icons.person_outline_rounded, "PASSENGER", b["user_name"]),
                    Text("₹${b["total_amount"]}", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20, color: const Color(0xFF7367F0))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoItem(String label, String value, {CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.start}) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(label, style: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 10, fontWeight: FontWeight.bold)),
        Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF000842))),
      ],
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF7367F0)),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 9, fontWeight: FontWeight.bold)),
            Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87)),
          ],
        ),
      ],
    );
  }
}
