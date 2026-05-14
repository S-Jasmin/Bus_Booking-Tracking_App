import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'where_is_my_bus.dart';

class BusBookingPage extends StatefulWidget {
  final Map<String, dynamic> bus;
  final String userEmail;
  const BusBookingPage({super.key, required this.bus, required this.userEmail});

  @override
  State<BusBookingPage> createState() => _BusBookingPageState();
}

class _BusBookingPageState extends State<BusBookingPage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _upiOrCardController = TextEditingController();

  String? _gender;
  String? _paymentMethod;
  DateTime? _selectedDate;
  List<String> selectedSeats = [];
  double ticketPrice = 0;
  double discount = 0;
  double total = 0;

  final DatabaseReference _bookingRef =
  FirebaseDatabase.instance.ref("bookings");
  final DatabaseReference _busRef = FirebaseDatabase.instance.ref("buses");

  final List<String> seatLayout = [
    "A1", "A2", "A3", "A4",
    "B1", "B2", "B3", "B4",
    "C1", "C2", "C3", "C4",
    "D1", "D2", "D3", "D4",
    "E1", "E2", "E3", "E4",
    "F1", "F2", "F3", "F4",
  ];

  Set<String> soldSeats = {};
  String _selectedFrom = "";
  String _selectedTo = "";

  @override
  void initState() {
    super.initState();
    ticketPrice = double.tryParse(widget.bus["seat_price"].toString()) ?? 0;
    _initializeRouteSelection();
    _fetchBookedSeats();
  }

  void _initializeRouteSelection() {
    final stops = _getBusStopsOrder();
    _selectedFrom = stops.first;
    _selectedTo = stops.last;
  }

  List<String> _getBusStopsOrder() {
    return [
      widget.bus["source"],
      ...(widget.bus["stops"] ?? []),
      widget.bus["destination"]
    ];
  }

  bool _isRouteOverlapping(int currentFrom, int currentTo, int bookedFrom, int bookedTo) {
    return (bookedFrom < currentTo && bookedTo > currentFrom);
  }

  Future<void> _fetchBookedSeats() async {
    try {
      final snapshot = await _bookingRef.get();
      Set<String> bookedSeats = {};

      if (snapshot.exists && snapshot.value != null) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        final allStops = _getBusStopsOrder();
        final currentFromIndex = allStops.indexOf(_selectedFrom);
        final currentToIndex = allStops.indexOf(_selectedTo);

        data.forEach((userKey, userBookings) {
          if (userBookings is Map) {
            userBookings.forEach((bookingKey, bookingData) {
              if (bookingData is Map) {
                final booking = Map<String, dynamic>.from(bookingData);
                if (booking["bus_id"] == widget.bus["bus_id"] &&
                    booking["date"] == _getFormattedDate(_selectedDate)) {
                  final bookedFrom = booking["from"] ?? "";
                  final bookedTo = booking["to"] ?? "";
                  final bookedFromIndex = allStops.indexOf(bookedFrom);
                  final bookedToIndex = allStops.indexOf(bookedTo);
                  final seats = booking["seats"]?.toString().split(",") ?? [];
                  bool isOverlapping = _isRouteOverlapping(
                      currentFromIndex, currentToIndex,
                      bookedFromIndex, bookedToIndex);
                  if (isOverlapping) bookedSeats.addAll(seats);
                }
              }
            });
          }
        });
      }

      setState(() {
        soldSeats = bookedSeats;
      });
    } catch (e) {
      debugPrint("Error fetching booked seats: $e");
    }
  }

  String _getFormattedDate(DateTime? date) {
    if (date == null) return "";
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  void _calculateTotal() {
    setState(() {
      total = ticketPrice * selectedSeats.length - discount;
    });
  }

  void _toggleSeat(String seat) {
    if (soldSeats.contains(seat)) return;
    setState(() {
      if (selectedSeats.contains(seat)) {
        selectedSeats.remove(seat);
      } else {
        selectedSeats.add(seat);
      }
      _calculateTotal();
    });
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _fetchBookedSeats();
      });
    }
  }

  Future<void> _confirmBooking() async {
    if (_nameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _gender == null ||
        _paymentMethod == null ||
        _selectedDate == null ||
        selectedSeats.isEmpty ||
        ((_paymentMethod == "UPI" || _paymentMethod == "Card") &&
            _upiOrCardController.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    final rawEmail = widget.userEmail.trim();
    final safeEmail = rawEmail.isEmpty
        ? "unknown_user"
        : rawEmail
        .replaceAll('.', '_')
        .replaceAll('#', '_')
        .replaceAll('\$', '_')
        .replaceAll('[', '_')
        .replaceAll(']', '_');

    final bookingData = {
      "bus_id": widget.bus["bus_id"],
      "user_name": _nameController.text.trim(),
      "user_email": rawEmail.isEmpty ? "unknown_user" : rawEmail,
      "bus_name": widget.bus["bus_name"],
      "bus_number": widget.bus["bus_number"] ?? "N/A",
      "route": "${widget.bus["source"]} - ${widget.bus["destination"]}",
      "from": _selectedFrom,
      "to": _selectedTo,
      "date": _getFormattedDate(_selectedDate),
      "phone": _phoneController.text.trim(),
      "gender": _gender,
      "payment_method": _paymentMethod,
      "payment_number": _upiOrCardController.text.trim(),
      "seats": selectedSeats.join(","),
      "seat_price": ticketPrice,
      "total_amount": total,
      "timestamp": DateTime.now().toIso8601String(),
    };

    try {
      await _bookingRef.child(safeEmail).push().set(bookingData);
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BookingSuccessPage(ticketData: bookingData),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error booking seat: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("BOOK YOUR SEAT", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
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
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              children: [
                // Bus Quick Info Header
                FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.bus["bus_name"] ?? "Bus", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                            Text(widget.bus["bus_type"] ?? "", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(20)),
                          child: Text("₹$ticketPrice / seat", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                FadeInUp(
                  duration: const Duration(milliseconds: 800),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle("Passenger Details", Icons.person_outline),
                          const SizedBox(height: 16),
                          _buildPassengerForm(),
                          const SizedBox(height: 24),
                          
                          _buildSectionTitle("Select Route & Date", Icons.route_outlined),
                          const SizedBox(height: 16),
                          _buildRouteSelector(),
                          const SizedBox(height: 24),
                          
                          _buildSectionTitle("Seat Selection", Icons.airline_seat_recline_normal_outlined),
                          const SizedBox(height: 10),
                          _buildLegend(),
                          const SizedBox(height: 20),
                          _buildDriverAndSeats(),
                          const SizedBox(height: 24),
                          
                          _buildPriceSummary(),
                          const SizedBox(height: 24),
                          
                          ElevatedButton(
                            onPressed: _confirmBooking,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 55),
                              backgroundColor: const Color(0xFF000842),
                            ),
                            child: Text("CONTINUE TO PAYMENT", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, letterSpacing: 1)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF000842)),
        const SizedBox(width: 8),
        Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF000842))),
      ],
    );
  }

  Widget _buildPassengerForm() {
    return Column(
      children: [
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: "Full Name",
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: "Phone Number",
            prefixIcon: Icon(Icons.phone_android_outlined),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: "Gender"),
                items: const [
                  DropdownMenuItem(value: "Male", child: Text("Male")),
                  DropdownMenuItem(value: "Female", child: Text("Female")),
                  DropdownMenuItem(value: "Other", child: Text("Other")),
                ],
                onChanged: (v) => setState(() => _gender = v),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: "Payment"),
                items: const [
                  DropdownMenuItem(value: "UPI", child: Text("UPI")),
                  DropdownMenuItem(value: "Cash", child: Text("Cash")),
                  DropdownMenuItem(value: "Card", child: Text("Card")),
                ],
                onChanged: (v) => setState(() => _paymentMethod = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_paymentMethod == "UPI" || _paymentMethod == "Card") ...[
          FadeInDown(
            duration: const Duration(milliseconds: 300),
            child: TextField(
              controller: _upiOrCardController,
              keyboardType: _paymentMethod == "Card" ? TextInputType.number : TextInputType.text,
              decoration: InputDecoration(
                labelText: _paymentMethod == "UPI" ? "UPI ID" : "Card Number",
                prefixIcon: Icon(_paymentMethod == "UPI" ? Icons.qr_code_rounded : Icons.credit_card_rounded),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          readOnly: true,
          onTap: _pickDate,
          decoration: InputDecoration(
            labelText: "Travel Date",
            hintText: _selectedDate == null ? "Select Date" : _getFormattedDate(_selectedDate),
            prefixIcon: const Icon(Icons.calendar_today_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem(Colors.white, "Available", Colors.grey[300]!),
        const SizedBox(width: 16),
        _legendItem(Colors.grey[400]!, "Booked", Colors.grey[400]!),
        const SizedBox(width: 16),
        _legendItem(const Color(0xFF7367F0), "Selected", const Color(0xFF7367F0)),
      ],
    );
  }

  Widget _legendItem(Color color, String label, Color borderColor) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildDriverAndSeats() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _driverBox("Entry", Icons.door_back_door_outlined),
              _driverBox("Driver", Icons.directions_bus_outlined),
            ],
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: seatLayout.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 1.0,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              String seat = seatLayout[index];
              bool isSelected = selectedSeats.contains(seat);
              bool isSold = soldSeats.contains(seat);

              return GestureDetector(
                onTap: () => _toggleSeat(seat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSold ? Colors.grey[300] : (isSelected ? const Color(0xFF7367F0) : Colors.white),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSold ? Colors.grey[300]! : (isSelected ? const Color(0xFF7367F0) : Colors.grey[300]!),
                      width: 2,
                    ),
                    boxShadow: isSelected ? [BoxShadow(color: const Color(0xFF7367F0).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.airline_seat_recline_normal,
                          size: 20,
                          color: isSold ? Colors.grey[500] : (isSelected ? Colors.white : Colors.grey[400]),
                        ),
                        Text(
                          seat,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            color: isSold ? Colors.grey[500] : (isSelected ? Colors.white : Colors.grey[600]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _driverBox(String title, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey[400], size: 24),
        const SizedBox(height: 4),
        Text(title, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[500])),
      ],
    );
  }

  Widget _buildPriceSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF000842).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _priceRow("Base Fare", "₹$ticketPrice x ${selectedSeats.length}"),
          if (discount > 0) _priceRow("Discount", "-₹$discount", color: Colors.green),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Total Amount", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
              Text("₹$total", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20, color: const Color(0xFF000842))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(color: Colors.grey[600])),
          Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _buildRouteSelector() {
    final stops = _getBusStopsOrder();
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            value: _selectedFrom,
            decoration: const InputDecoration(labelText: "From"),
            items: stops.map((stop) => DropdownMenuItem(value: stop, child: Text(stop))).toList(),
            onChanged: (value) {
              setState(() {
                _selectedFrom = value!;
                final fromIndex = stops.indexOf(_selectedFrom);
                final toIndex = stops.indexOf(_selectedTo);
                if (toIndex <= fromIndex) {
                  _selectedTo = stops.length > fromIndex + 1 ? stops[fromIndex + 1] : stops.last;
                }
                _fetchBookedSeats();
              });
            },
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Icon(Icons.arrow_forward_rounded, color: Colors.grey),
        ),
        Expanded(
          child: DropdownButtonFormField<String>(
            value: _selectedTo,
            decoration: const InputDecoration(labelText: "To"),
            items: stops.map((stop) {
              final fromIndex = stops.indexOf(_selectedFrom);
              final stopIndex = stops.indexOf(stop);
              return DropdownMenuItem(
                value: stop,
                enabled: stopIndex > fromIndex,
                child: Text(stop),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedTo = value!;
                _fetchBookedSeats();
              });
            },
          ),
        ),
      ],
    );
  }
}

// SUCCESS PAGE
class BookingSuccessPage extends StatelessWidget {
  final Map<String, dynamic> ticketData;
  const BookingSuccessPage({super.key, required this.ticketData});

  @override
  Widget build(BuildContext context) {
    final total = ticketData['total_amount'] ?? 0;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF000842), Color(0xFF7367F0)],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeInDown(
                duration: const Duration(seconds: 1),
                child: const Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 100),
              ),
              const SizedBox(height: 20),
              FadeIn(
                delay: const Duration(milliseconds: 500),
                child: Text(
                  "BOOKING SUCCESSFUL!",
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2),
                ),
              ),
              const SizedBox(height: 40),
              FadeInUp(
                delay: const Duration(milliseconds: 800),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 30),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    children: [
                      _ticketInfoRow("Passenger", ticketData['user_name']),
                      _ticketInfoRow("Bus", ticketData['bus_name']),
                      _ticketInfoRow("Route", "${ticketData['from']} → ${ticketData['to']}"),
                      _ticketInfoRow("Date", ticketData['date']),
                      _ticketInfoRow("Seats", ticketData['seats']),
                      const Divider(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Amount Paid", style: GoogleFonts.poppins(color: Colors.grey[600])),
                          Text("₹$total", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.green[700])),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 50),
              FadeInUp(
                delay: const Duration(seconds: 1),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WhereIsMyBusPage(
                          userEmail: ticketData['user_email'] ?? '',
                          userName: ticketData['user_name'] ?? '',
                          userPhone: ticketData['phone'] ?? '',
                          userId: 0,
                        ),
                      ),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.home_rounded),
                  label: Text("BACK TO DASHBOARD", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF000842),
                    minimumSize: const Size(250, 55),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ticketInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 13)),
          Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFF000842), fontSize: 14)),
        ],
      ),
    );
  }
}
