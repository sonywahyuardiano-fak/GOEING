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

  @override
  Widget build(BuildContext context) {
    if (bus == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Complete Booking')),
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
            return _CompleteBookingContent(
              bus: buses.first,
              selectedSeats: selectedSeats,
            );
          },
        ),
      );
    }

    return _CompleteBookingContent(bus: bus!, selectedSeats: selectedSeats);
  }
}

class _CompleteBookingContent extends StatelessWidget {
  final BusModel bus;
  final List<String> selectedSeats;

  const _CompleteBookingContent({
    required this.bus,
    required this.selectedSeats,
  });

  @override
  Widget build(BuildContext context) {
    final seatCount = selectedSeats.length;
    final singlePrice = bus.hargaTiket;
    final totalPrice = singlePrice * seatCount;

    final singlePriceStr =
        'IDR ${singlePrice.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
    final totalPriceStr =
        'IDR ${totalPrice.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    onPressed: () =>
                        navigateBack(context, fallbackRoute: AppRoutes.home),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF5188B1),
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Complete Booking',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3B6291),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                ],
              ),
              const SizedBox(height: 30),

              // Card Ringkasan Detail Tiket
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFC),
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
                  children: [
                    _buildInfoRow('Ticket:', '$seatCount Kursi'),
                    const SizedBox(height: 16),
                    _buildInfoRow('Bus No:', bus.nomorBus),
                    const SizedBox(height: 16),
                    _buildInfoRow('Rute:', '${bus.asal} -> ${bus.tujuan}'),
                    const SizedBox(height: 16),
                    _buildInfoRow('Jadwal:', '${bus.tanggal} (${bus.waktu})'),
                    const SizedBox(height: 16),
                    _buildInfoRow('Seat No.:', selectedSeats.join(', ')),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Card Total Harga
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFC),
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(color: Colors.black12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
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
              ),
              const SizedBox(height: 8),

              Padding(
                padding: const EdgeInsets.only(left: 4.0),
                child: Text(
                  'Per ticket is $singlePriceStr',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ),
              const SizedBox(height: 80),

              Center(
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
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
                      backgroundColor: const Color(0xFF5188B1),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Lanjutkan ke Pembayaran',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
