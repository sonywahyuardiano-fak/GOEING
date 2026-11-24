import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import '../../home/screens/choose_seat_screen.dart';
import '../../../models/bus_model.dart';
import '../../../models/seat_model.dart';
import '../../../services/supabase_service.dart';

class BusDetailScreen extends StatelessWidget {
  final BusModel? bus;
  final int passengers;

  const BusDetailScreen({super.key, this.bus, this.passengers = 2});

  @override
  Widget build(BuildContext context) {
    if (bus == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Bus')),
        body: FutureBuilder<List<BusModel>>(
          future: SupabaseService.instance.getBuses(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final buses = snapshot.data ?? [];
            if (buses.isEmpty) {
              return const Center(child: Text('Data bus tidak ditemukan.'));
            }
            return _BusDetailContent(bus: buses.first, passengers: passengers);
          },
        ),
      );
    }

    return _BusDetailContent(bus: bus!, passengers: passengers);
  }
}

class _BusDetailContent extends StatefulWidget {
  final BusModel bus;
  final int passengers;

  const _BusDetailContent({required this.bus, required this.passengers});

  @override
  State<_BusDetailContent> createState() => _BusDetailContentState();
}

class _BusDetailContentState extends State<_BusDetailContent> {
  late int _selectedSeatsCount;

  @override
  void initState() {
    super.initState();
    _selectedSeatsCount = widget.passengers;
  }

  @override
  Widget build(BuildContext context) {
    final bus = widget.bus;
    final singlePrice = bus.hargaTiket;
    final totalPrice = singlePrice * _selectedSeatsCount;

    final singlePriceStr =
        'IDR ${singlePrice.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
    final totalPriceStr =
        'IDR ${totalPrice.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Image
            Stack(
              children: [
                Image.asset(
                  'assets/images/byd-adl-enviro200ev-2-resized 1.png',
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 220,
                    color: const Color(0xFF1F3553),
                    child: const Center(
                      child: Icon(
                        Icons.directions_bus,
                        size: 70,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: CircleAvatar(
                      backgroundColor: Colors.black.withOpacity(0.4),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => navigateBack(
                          context,
                          fallbackRoute: AppRoutes.home,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5188B1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        bus.nomorBus,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Detail Bus
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bus.tanggal,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Armada: ${bus.nomorBus}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Rute & Waktu
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bus.asal,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF3B6291),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bus.waktu,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: const [
                            Icon(Icons.circle, size: 8, color: Colors.black54),
                            Text(
                              ' --------> ',
                              style: TextStyle(color: Colors.black45),
                            ),
                            Icon(
                              Icons.location_on,
                              size: 16,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              bus.tujuan,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF3B6291),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tujuan',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Ketersediaan Kursi Realtime
                  const Text(
                    'Available Seats',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  StreamBuilder<List<SeatModel>>(
                    stream: SupabaseService.instance.streamSeats(bus.idBus),
                    builder: (context, seatSnapshot) {
                      final seats = seatSnapshot.data ?? [];
                      final availableCount = seats
                          .where((s) => s.isAvailable)
                          .length;
                      final totalCount = seats.isNotEmpty ? seats.length : 29;

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$availableCount / $totalCount kursi tersedia',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '2*2 Seat Arrangement',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Jumlah Kursi yang Dipesan
                  Text(
                    'Select the number of seats',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButton<int>(
                      value: _selectedSeatsCount,
                      underline: const SizedBox(),
                      isDense: true,
                      items: List.generate(6, (i) => i + 1).map((val) {
                        return DropdownMenuItem<int>(
                          value: val,
                          child: Text(
                            '$val Kursi',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedSeatsCount = val;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Fasilitas
                  const Text(
                    'Facility',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (bus.deskripsiFasilitas != null &&
                      bus.deskripsiFasilitas!.isNotEmpty) ...[
                    Text(
                      bus.deskripsiFasilitas!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  _buildFacilityRow(Icons.event_seat, 'Comfort Seats'),
                  const SizedBox(height: 8),
                  _buildFacilityRow(
                    Icons.access_time_rounded,
                    'On Time Guarantee',
                  ),
                  const SizedBox(height: 8),
                  _buildFacilityRow(
                    Icons.work_outline_rounded,
                    'Luggage Storage Space',
                  ),
                  const SizedBox(height: 16),

                  // Harga per Tiket
                  Text(
                    '$singlePriceStr / Ticket',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Divider(height: 1, thickness: 0.5),
                  ),

                  // Total Harga & Tombol Pilih Kursi
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_selectedSeatsCount * $singlePriceStr',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            totalPriceStr,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD97706),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: 140,
                        height: 42,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              AppPageRoute(
                                name: AppRoutes.chooseSeat,
                                arguments: {
                                  ...busRouteData(bus),
                                  'passengersCount': _selectedSeatsCount,
                                },
                                builder: (context) => ChooseSeatScreen(
                                  bus: bus,
                                  passengersCount: _selectedSeatsCount,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF5188B1),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text(
                            'Pilih Kursi',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFacilityRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 10),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
