
import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import '../../home/screens/payment_screen.dart';
import '../../../models/bus_model.dart';
import '../../../services/supabase_service.dart';

class CompleteBookingScreen extends StatelessWidget {
  final BusModel? bus;
  final List<String> selectedSeats;

  const CompleteBookingScreen({
    super.key,
    this.bus,
    this.selectedSeats = const ['1A', '1B'],
  });

  static const Color navy = Color(0xFF1F3553);
  static const Color blue = Color(0xFF5188B1);
  static const Color orange = Color(0xFFF28A32);
  static const Color background = Color(0xFFF4F7FB);

  @override
  Widget build(BuildContext context) {
    if (bus == null) {
      return Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: const Text('Complete Booking'),
          backgroundColor: Colors.white,
          foregroundColor: navy,
          elevation: 0,
        ),
        body: FutureBuilder<List<BusModel>>(
          future: SupabaseService.instance.getBuses(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: blue),
              );
            }

            if (snapshot.hasError) {
              return const Center(
                child: Text('Gagal memuat data bus.'),
              );
            }

            final buses = snapshot.data ?? [];

            if (buses.isEmpty) {
              return const Center(
                child: Text('Data bus tidak ditemukan.'),
              );
            }

            return _CompleteBookingContent(
              bus: buses.first,
              selectedSeats: selectedSeats,
            );
          },
        ),
      );
    }

    return _CompleteBookingContent(
      bus: bus!,
      selectedSeats: selectedSeats,
    );
  }
}

class _CompleteBookingContent extends StatelessWidget {
  final BusModel bus;
  final List<String> selectedSeats;

  const _CompleteBookingContent({
    required this.bus,
    required this.selectedSeats,
  });

  static const Color navy = Color(0xFF1F3553);
  static const Color blue = Color(0xFF5188B1);
  static const Color orange = Color(0xFFF28A32);
  static const Color background = Color(0xFFF4F7FB);
  static const Color secondary = Color(0xFF718096);

  String _formatPrice(num price) {
    return 'IDR ${price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )}';
  }

  @override
  Widget build(BuildContext context) {
    final seatCount = selectedSeats.length;
    final singlePrice = bus.hargaTiket;
    final totalPrice = singlePrice * seatCount;

    final singlePriceStr = _formatPrice(singlePrice);
    final totalPriceStr = _formatPrice(totalPrice);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 18,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HEADER
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: const Color(0xFFE5EAF0),
                            ),
                          ),
                          child: IconButton(
                            onPressed: () => navigateBack(
                              context,
                              fallbackRoute: AppRoutes.home,
                            ),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: navy,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Center(
                            child: Text(
                              'Complete Booking',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: navy,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // PAGE INTRODUCTION
                    const Text(
                      'Konfirmasi Pesanan',
                      style: TextStyle(
                        color: navy,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Periksa kembali detail perjalanan sebelum melanjutkan pembayaran.',
                      style: TextStyle(
                        color: secondary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // BOOKING SUMMARY CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFFE8EDF3),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: navy.withOpacity(0.04),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF2F8),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: const Icon(
                                  Icons.confirmation_number_outlined,
                                  color: blue,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Ringkasan Tiket',
                                  style: TextStyle(
                                    color: navy,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF2F8),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$seatCount Tiket',
                                  style: const TextStyle(
                                    color: blue,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),
                          const Divider(
                            color: Color(0xFFE8EDF3),
                            height: 1,
                          ),
                          const SizedBox(height: 18),

                          _buildInfoRow(
                            icon: Icons.directions_bus_outlined,
                            label: 'Nomor Bus',
                            value: bus.nomorBus,
                          ),
                          const SizedBox(height: 18),

                          _buildInfoRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Tanggal',
                            value: bus.tanggal,
                          ),
                          const SizedBox(height: 18),

                          _buildInfoRow(
                            icon: Icons.access_time_rounded,
                            label: 'Waktu Berangkat',
                            value: bus.waktu,
                          ),

                          const SizedBox(height: 20),
                          const Divider(
                            color: Color(0xFFE8EDF3),
                            height: 1,
                          ),
                          const SizedBox(height: 18),

                          // ROUTE
                          const Text(
                            'Rute Perjalanan',
                            style: TextStyle(
                              color: secondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 13),

                          Row(
                            children: [
                              Column(
                                children: [
                                  Container(
                                    width: 11,
                                    height: 11,
                                    decoration: const BoxDecoration(
                                      color: blue,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Container(
                                    height: 30,
                                    width: 2,
                                    color: const Color(0xFFD5E2EC),
                                  ),
                                  const Icon(
                                    Icons.location_on,
                                    color: orange,
                                    size: 18,
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      bus.asal,
                                      style: const TextStyle(
                                        color: navy,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 25),
                                    Text(
                                      bus.tujuan,
                                      style: const TextStyle(
                                        color: navy,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),
                          const Divider(
                            color: Color(0xFFE8EDF3),
                            height: 1,
                          ),
                          const SizedBox(height: 18),

                          // SELECTED SEATS
                          const Text(
                            'Kursi yang Dipilih',
                            style: TextStyle(
                              color: secondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),

                          if (selectedSeats.isEmpty)
                            const Text(
                              'Belum ada kursi yang dipilih.',
                              style: TextStyle(
                                color: secondary,
                                fontSize: 13,
                              ),
                            )
                          else
                            Wrap(
                              spacing: 9,
                              runSpacing: 9,
                              children: selectedSeats.map((seat) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEAF2F8),
                                    borderRadius: BorderRadius.circular(9),
                                    border: Border.all(
                                      color: const Color(0xFFD5E5F1),
                                    ),
                                  ),
                                  child: Text(
                                    seat,
                                    style: const TextStyle(
                                      color: blue,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // PRICE SUMMARY
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFFE8EDF3),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: navy.withOpacity(0.04),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Rincian Pembayaran',
                            style: TextStyle(
                              color: navy,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 18),

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Harga per tiket',
                                style: TextStyle(
                                  color: secondary,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                singlePriceStr,
                                style: const TextStyle(
                                  color: navy,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 13),

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Jumlah tiket',
                                style: TextStyle(
                                  color: secondary,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '$seatCount tiket',
                                style: const TextStyle(
                                  color: navy,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),

                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Divider(
                              color: Color(0xFFE8EDF3),
                              height: 1,
                            ),
                          ),

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Pembayaran',
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  totalPriceStr,
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                    color: orange,
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // INFORMATION
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2F8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: blue,
                            size: 19,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Pastikan data perjalanan dan nomor kursi sudah benar sebelum melanjutkan ke pembayaran.',
                              style: TextStyle(
                                color: navy,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 26),

                    // PAYMENT BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: selectedSeats.isEmpty
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  AppPageRoute(
                                    name: AppRoutes.payment,
                                    arguments: {
                                      ...busRouteData(bus),
                                      'selectedSeats': selectedSeats,
                                      'totalAmount': totalPrice,
                                    },
                                    builder: (context) => PaymentScreen(
                                      bus: bus,
                                      selectedSeats: selectedSeats,
                                      totalAmount: totalPrice,
                                    ),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: blue,
                          disabledBackgroundColor:
                              const Color(0xFFB8C7D3),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Lanjutkan ke Pembayaran',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 9),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 19,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2F8),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            color: blue,
            size: 18,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: secondary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: navy,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
