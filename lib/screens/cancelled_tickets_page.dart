import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';

class CancelledTicketsPage extends StatefulWidget {
  const CancelledTicketsPage({super.key});

  @override
  State<CancelledTicketsPage> createState() => _CancelledTicketsPageState();
}

class _CancelledTicketsPageState extends State<CancelledTicketsPage> {
  List<Map<String, dynamic>> cancelledTickets = [];
  bool isLoading = true;

  Future<void> fetchCancelledTickets() async {
    try {
      final DatabaseReference ref =
      FirebaseDatabase.instance.ref('cancel_tickets');
      final DataSnapshot snapshot = await ref.get();

      if (snapshot.exists) {
        List<Map<String, dynamic>> allTickets = [];

        // Loop through all users and their tickets
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        data.forEach((userKey, userTickets) {
          if (userTickets is Map) {
            final userData = Map<String, dynamic>.from(userTickets);
            userData.forEach((ticketId, ticket) {
              final ticketMap = Map<String, dynamic>.from(ticket);

              // Extract username and phone from userKey if not stored inside ticket
              String userName =
                  ticketMap["user_name"] ?? userKey.split('_').first;
              String phone = ticketMap["phone"] ?? "";

              allTickets.add({
                "user_name": userName,
                "phone": phone,
                "bus_name": ticketMap["bus_name"] ?? "",
                "date": ticketMap["date"] ?? "",
                "from": ticketMap["from"] ?? "",
                "to": ticketMap["to"] ?? "",
                "seats": ticketMap["seats"] ?? "",
                "total_price": ticketMap["total_price"]?.toString() ?? "N/A",
              });
            });
          }
        });

        if (mounted) {
          setState(() {
            cancelledTickets = allTickets;
            isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            cancelledTickets = [];
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  void initState() {
    super.initState();
    fetchCancelledTickets();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'CANCELLED TRIPS',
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
              : cancelledTickets.isEmpty
                  ? Center(
                      child: Text(
                        "No cancelled tickets found",
                        style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      itemCount: cancelledTickets.length,
                      itemBuilder: (context, index) {
                        final ticket = cancelledTickets[index];
                        return FadeInUp(
                          delay: Duration(milliseconds: 100 * index),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.white.withOpacity(0.1)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        ticket['bus_name']?.toUpperCase() ?? 'UNKNOWN BUS',
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
                                      ),
                                      child: Text(
                                        "CANCELLED",
                                        style: GoogleFonts.poppins(
                                          color: Colors.redAccent,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(color: Colors.white10, height: 24),
                                Row(
                                  children: [
                                    const Icon(Icons.person_outline, size: 16, color: Colors.white54),
                                    const SizedBox(width: 8),
                                    Text(
                                      ticket['user_name'] ?? 'Unknown User',
                                      style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w500),
                                    ),
                                    const Spacer(),
                                    const Icon(Icons.phone_outlined, size: 16, color: Colors.white54),
                                    const SizedBox(width: 8),
                                    Text(
                                      ticket['phone'] ?? 'N/A',
                                      style: GoogleFonts.poppins(color: Colors.white70),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today_outlined, size: 16, color: Colors.white54),
                                    const SizedBox(width: 8),
                                    Text(
                                      ticket['date'] ?? 'No date',
                                      style: GoogleFonts.poppins(color: Colors.white70),
                                    ),
                                    const Spacer(),
                                    const Icon(Icons.event_seat_outlined, size: 16, color: Colors.white54),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Seats: ${ticket['seats']}",
                                      style: GoogleFonts.poppins(color: Colors.white70),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text("ROUTE", style: GoogleFonts.poppins(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
                                            Text(
                                              "${ticket['from']} → ${ticket['to']}",
                                              style: GoogleFonts.poppins(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text("REFUNDED", style: GoogleFonts.poppins(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                                          Text(
                                            "₹${ticket['total_price']}",
                                            style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
