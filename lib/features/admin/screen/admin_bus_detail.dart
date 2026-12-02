
import 'package:flutter/material.dart';

import '../../../utils/app_routes.dart';
import '../../admin/screen/admin_seat_layout_screen.dart';
import '../../../models/bus_model.dart';
import '../../../models/seat_model.dart';
import '../../../services/supabase_service.dart';

class BusDetailScreen extends StatelessWidget {
  final BusModel? bus;

  const BusDetailScreen({super.key, this.bus});

  static const Color navy = Color(0xFF18365B);
  static const Color blue = Color(0xFF5188B1);
  static const Color orange = Color(0xFFF28A32);
  static const Color background = Color(0xFFF4F7FB);

  @override
  Widget build(BuildContext context) {
    if (bus == null) {
      return Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: const Text(
            'Detail Bus',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.white,
          foregroundColor: navy,
          elevation: 0,
        ),
        body: FutureBuilder<List<BusModel>>(
          future: SupabaseService.instance.getBuses(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: navy),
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

  static const Color navy = Color(0xFF18365B);
  static const Color blue = Color(0xFF5188B1);
  static const Color orange = Color(0xFFF28A32);
  static const Color background = Color(0xFFF4F7FB);

  String get priceStr {
    final formatted = bus.hargaTiket
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );

    return 'IDR $formatted';
  }

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 230,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/byd-adl-enviro200ev-2-resized 1.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: navy,
                child: const Center(
                  child: Icon(
                    Icons.directions_bus,
                    size: 75,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),

          // Lapisan gelap agar header lebih jelas
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.35),
                  Colors.transparent,
                  navy.withOpacity(0.75),
                ],
              ),
            ),
          ),

          // Tombol kembali
          Positioned(
            top: 12,
            left: 18,
            child: SafeArea(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.35),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: () {
                    navigateBack(
                      context,
                      fallbackRoute: AppRoutes.adminHome,
                    );
                  },
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),

          // Informasi nomor bus
          Positioned(
            left: 22,
            right: 22,
            bottom: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: orange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'DETAIL ARMADA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  bus.nomorBus,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${bus.tanggal} • ${bus.waktu}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: navy,
        ),
      ),
    );
  }

  Widget _buildRouteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'KOTA ASAL',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  bus.asal,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 14,
                      color: blue,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      bus.waktu,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: orange,
                  size: 27,
                ),
                Container(
                  margin: const EdgeInsets.only(top: 5),
                  width: 35,
                  height: 2,
                  color: Colors.grey.shade300,
                ),
              ],
            ),
          ),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'KOTA TUJUAN',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  bus.tujuan,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                const Text(
                  'Tujuan perjalanan',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeatStatus() {
    return StreamBuilder<List<SeatModel>>(
      stream: SupabaseService.instance.streamSeats(bus.idBus),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: CircularProgressIndicator(color: navy),
            ),
          );
        }

        if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Gagal memuat status kursi.',
              style: TextStyle(color: Colors.red),
            ),
          );
        }

        final seats = snapshot.data ?? [];

        final availableCount =
            seats.where((seat) => seat.isAvailable).length;

        final reservedCount =
            seats.where((seat) => seat.isReserved).length;

        final totalCount = seats.isNotEmpty ? seats.length : 29;

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 20,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.025),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildSeatItem(
                  value: '$availableCount',
                  label: 'Tersedia',
                  color: Colors.green,
                  icon: Icons.event_seat_outlined,
                ),
              ),
              Container(
                width: 1,
                height: 55,
                color: Colors.grey.shade200,
              ),
              Expanded(
                child: _buildSeatItem(
                  value: '$reservedCount',
                  label: 'Terisi / Dipesan',
                  color: Colors.redAccent,
                  icon: Icons.event_seat,
                ),
              ),
              Container(
                width: 1,
                height: 55,
                color: Colors.grey.shade200,
              ),
              Expanded(
                child: _buildSeatItem(
                  value: '$totalCount',
                  label: 'Total Kursi',
                  color: navy,
                  icon: Icons.airline_seat_recline_normal,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSeatItem({
    required String value,
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          size: 20,
          color: color,
        ),
        const SizedBox(height: 7),
        Text(
          value,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildFacilitiesCard() {
    final facilities =
        bus.deskripsiFasilitas != null &&
                bus.deskripsiFasilitas!.trim().isNotEmpty
            ? bus.deskripsiFasilitas!
            : 'AC, Reclining Seat, Audio, Charging Port';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E8),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.wifi,
              color: orange,
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              facilities,
              style: const TextStyle(
                fontSize: 13,
                height: 1.6,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFE5C9),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE8D1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.payments_outlined,
              color: orange,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Harga per Tiket',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  priceStr,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD97706),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeatButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            AppPageRoute(
              name: AppRoutes.adminSeatLayout,
              arguments: busRouteData(bus),
              builder: (context) => AdminSeatLayoutScreen(bus: bus),
            ),
          );
        },
        icon: const Icon(
          Icons.event_seat_outlined,
          color: Colors.white,
          size: 21,
        ),
        label: const Text(
          'Kelola Denah Kursi Bus',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: navy,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Informasi Perjalanan'),
                  _buildRouteCard(),

                  const SizedBox(height: 25),

                  _buildSectionTitle('Status Kursi (Realtime)'),
                  _buildSeatStatus(),

                  const SizedBox(height: 25),

                  _buildSectionTitle('Fasilitas Bus'),
                  _buildFacilitiesCard(),

                  const SizedBox(height: 22),

                  _buildPriceCard(),

                  const SizedBox(height: 25),

                  _buildSeatButton(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
