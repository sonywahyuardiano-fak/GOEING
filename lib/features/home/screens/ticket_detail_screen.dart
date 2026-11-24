import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import 'refund_screen.dart';
import '../../../models/booking_model.dart';

class TicketDetailScreen extends StatelessWidget {
  final BookingModel? booking;

  const TicketDetailScreen({super.key, this.booking});

  @override
  Widget build(BuildContext context) {
    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Tiket')),
        body: const Center(child: Text('Data tiket tidak ditemukan.')),
      );
    }

    final bus = booking!.bus;
    final busName = bus?.nomorBus ?? 'Bus';
    final dateStr =
        bus?.tanggal ??
        (booking!.tanggalPesan?.toString().split(' ').first ?? '-');
    final timeStr = bus?.waktu ?? '-';
    final asalStr = bus?.asal ?? 'Asal';
    final tujuanStr = bus?.tujuan ?? 'Tujuan';
    final seatCount = booking!.jumlahKursi;
    final seatNums = booking!.nomorKursi ?? '-';
    final priceStr =
        'IDR ${booking!.totalPembayaran.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';

    final isRefundedOrProcessing = booking!.statusPemesanan
        .toLowerCase()
        .contains('refund');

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
                        busName,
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
                    dateStr,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bus No. $busName',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Rute Card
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
                              asalStr,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF3B6291),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              timeStr,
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
                              tujuanStr,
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

                  // Status Pemesanan
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Status Tiket:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isRefundedOrProcessing
                              ? Colors.orange.shade100
                              : Colors.green.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          booking!.statusPemesanan.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isRefundedOrProcessing
                                ? Colors.orange.shade900
                                : Colors.green.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Kursi
                  Text(
                    'Nomor Kursi ($seatCount)',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    seatNums,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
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
                  if (bus?.deskripsiFasilitas != null &&
                      bus!.deskripsiFasilitas!.isNotEmpty) ...[
                    Text(
                      bus.deskripsiFasilitas!,
                      style: const TextStyle(fontSize: 13),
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
                    'Storage Space',
                  ),
                  const SizedBox(height: 16),

                  // Total Pembayaran
                  Text(
                    'Total Bayar: $priceStr',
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

                  // Tombol Refund
                  Center(
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isRefundedOrProcessing
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  AppPageRoute(
                                    name: AppRoutes.refund,
                                    arguments: bookingRouteData(booking),
                                    builder: (context) =>
                                        RefundScreen(booking: booking),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC51D0F),
                          disabledBackgroundColor: Colors.grey.shade300,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          isRefundedOrProcessing
                              ? 'Refund Sedang Diajukan / Selesai'
                              : 'Refund',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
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
