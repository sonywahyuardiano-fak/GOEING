import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import '../../admin/screen/admin_seat_layout_screen.dart';
import '../../../models/bus_model.dart';
import '../../../models/seat_model.dart';
import '../../../services/supabase_service.dart';

class BusDetailScreen extends StatelessWidget {
  final BusModel? bus;

  const BusDetailScreen({super.key, this.bus});

  @override
  Widget build(BuildContext context) {
    if (bus == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Bus Admin')),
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
            return _AdminBusDetailContent(bus: buses.first);
          },
        ),
      );
    }

    return _AdminBusDetailContent(bus: bus!);
  }
}

class _AdminBusDetailContent extends StatelessWidget {
  final BusModel bus;

  const _AdminBusDetailContent({required this.bus});

  @override
  Widget build(BuildContext context) {
    final priceStr =
        'IDR ${bus.hargaTiket.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';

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
                        size: 60,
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
                          fallbackRoute: AppRoutes.adminHome,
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
                        color: const Color(0xFF1F3553),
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
                    'Nomor Bus: ${bus.nomorBus}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Card Rute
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
                                color: Color(0xFF1F3553),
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
                                color: Color(0xFF1F3553),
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

                  // Ketersediaan Kursi
                  const Text(
                    'Status Kursi (Realtime)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  StreamBuilder<List<SeatModel>>(
                    stream: SupabaseService.instance.streamSeats(bus.idBus),
                    builder: (context, snapshot) {
                      final seats = snapshot.data ?? [];
                      final availableCount = seats
                          .where((s) => s.isAvailable)
                          .length;
                      final reservedCount = seats
                          .where((s) => s.isReserved)
                          .length;
                      final totalCount = seats.isNotEmpty ? seats.length : 29;

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Text(
                                  '$availableCount',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                const Text(
                                  'Tersedia',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: 1,
                              height: 30,
                              color: Colors.grey.shade300,
                            ),
                            Column(
                              children: [
                                Text(
                                  '$reservedCount',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                                const Text(
                                  'Terisi / Dipesan',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: 1,
                              height: 30,
                              color: Colors.grey.shade300,
                            ),
                            Column(
                              children: [
                                Text(
                                  '$totalCount',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const Text(
                                  'Total Kursi',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Fasilitas
                  const Text(
                    'Fasilitas Bus',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    bus.deskripsiFasilitas != null &&
                            bus.deskripsiFasilitas!.isNotEmpty
                        ? bus.deskripsiFasilitas!
                        : 'AC, Reclining Seat, Audio, Charging Port',
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                  const SizedBox(height: 16),

                  // Harga per Tiket
                  Text(
                    'Harga Tiket: $priceStr',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.0),
                    child: Divider(height: 1, thickness: 0.5),
                  ),

                  // Tombol Kelola Denah Kursi
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          AppPageRoute(
                            name: AppRoutes.adminSeatLayout,
                            arguments: busRouteData(bus),
                            builder: (context) =>
                                AdminSeatLayoutScreen(bus: bus),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1F3553),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'Kelola Denah Kursi Bus',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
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
}
