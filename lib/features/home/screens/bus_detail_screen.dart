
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
          title: const Text('Detail Bus'),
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

            return _BusDetailContent(
              bus: buses.first,
              passengers: passengers,
            );
          },
        ),
      );
    }

    return _BusDetailContent(
      bus: bus!,
      passengers: passengers,
    );
  }
}

class _BusDetailContent extends StatefulWidget {
  final BusModel bus;
  final int passengers;

  const _BusDetailContent({
    required this.bus,
    required this.passengers,
  });

  @override
  State<_BusDetailContent> createState() => _BusDetailContentState();
}

class _BusDetailContentState extends State<_BusDetailContent> {
  late int _selectedSeatsCount;

  static const Color navy = Color(0xFF1F3553);
  static const Color blue = Color(0xFF5188B1);
  static const Color orange = Color(0xFFF28A32);
  static const Color background = Color(0xFFF4F7FB);
  static const Color secondary = Color(0xFF718096);

  @override
  void initState() {
    super.initState();
    _selectedSeatsCount = widget.passengers.clamp(1, 6);
  }

  String _formatPrice(num price) {
    return 'IDR ${price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )}';
  }

  @override
  Widget build(BuildContext context) {
    final bus = widget.bus;
    final singlePrice = bus.hargaTiket;
    final totalPrice = singlePrice * _selectedSeatsCount;

    final singlePriceStr = _formatPrice(singlePrice);
    final totalPriceStr = _formatPrice(totalPrice);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER IMAGE
                  Stack(
                    children: [
                      Image.asset(
                        'assets/images/byd-adl-enviro200ev-2-resized 1.png',
                        width: double.infinity,
                        height: 230,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: double.infinity,
                            height: 230,
                            color: navy,
                            child: const Center(
                              child: Icon(
                                Icons.directions_bus_rounded,
                                size: 85,
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                      Positioned(
                        top: 14,
                        left: 16,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                            ),
                            onPressed: () => navigateBack(
                              context,
                              fallbackRoute: AppRoutes.home,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 14,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: blue,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              bus.nomorBus,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // BUS IDENTITY
                        Text(
                          'Detail Perjalanan',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 14,
                              color: secondary,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              bus.tanggal,
                              style: const TextStyle(
                                fontSize: 13,
                                color: secondary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Icon(
                              Icons.directions_bus_outlined,
                              size: 15,
                              color: secondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Armada ${bus.nomorBus}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: secondary,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // ROUTE CARD
                        _buildSectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Rute Perjalanan',
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Column(
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: const BoxDecoration(
                                          color: blue,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      Container(
                                        width: 2,
                                        height: 42,
                                        color: const Color(0xFFD5E2EC),
                                      ),
                                      const Icon(
                                        Icons.location_on,
                                        size: 19,
                                        color: orange,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          bus.asal,
                                          style: const TextStyle(
                                            color: navy,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          bus.waktu,
                                          style: const TextStyle(
                                            color: secondary,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 23),
                                        Text(
                                          bus.tujuan,
                                          style: const TextStyle(
                                            color: navy,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        const Text(
                                          'Kota tujuan',
                                          style: TextStyle(
                                            color: secondary,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // AVAILABLE SEATS
                        _buildSectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Ketersediaan Kursi',
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 14),
                              StreamBuilder<List<SeatModel>>(
                                stream: SupabaseService.instance.streamSeats(
                                  bus.idBus,
                                ),
                                builder: (context, seatSnapshot) {
                                  final seats = seatSnapshot.data ?? [];
                                  final availableCount = seats
                                      .where((s) => s.isAvailable)
                                      .length;
                                  final totalCount =
                                      seats.isNotEmpty ? seats.length : 29;

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.event_seat_outlined,
                                                color: blue,
                                                size: 19,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                '$availableCount / $totalCount kursi',
                                                style: const TextStyle(
                                                  color: navy,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEAF2F8),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Text(
                                              '2 × 2',
                                              style: TextStyle(
                                                color: blue,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: LinearProgressIndicator(
                                          value: totalCount > 0
                                              ? availableCount / totalCount
                                              : 0,
                                          minHeight: 8,
                                          backgroundColor:
                                              const Color(0xFFE8EDF3),
                                          valueColor:
                                              const AlwaysStoppedAnimation<Color>(
                                            blue,
                                          ),
                                        ),
                                      ),
                                      if (seatSnapshot.connectionState ==
                                          ConnectionState.waiting) ...[
                                        const SizedBox(height: 8),
                                        const Text(
                                          'Memperbarui data kursi...',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: secondary,
                                          ),
                                        ),
                                      ],
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // SEAT SELECTION
                        _buildSectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Jumlah Kursi',
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Pilih jumlah kursi yang ingin dipesan.',
                                style: TextStyle(
                                  color: secondary,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: background,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    value: _selectedSeatsCount,
                                    isExpanded: true,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: blue,
                                    ),
                                    items: List.generate(6, (i) => i + 1)
                                        .map((val) {
                                      return DropdownMenuItem<int>(
                                        value: val,
                                        child: Text(
                                          '$val Kursi',
                                          style: const TextStyle(
                                            color: navy,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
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
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // FACILITIES
                        _buildSectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Fasilitas Bus',
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (bus.deskripsiFasilitas != null &&
                                  bus.deskripsiFasilitas!.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(
                                  bus.deskripsiFasilitas!,
                                  style: const TextStyle(
                                    color: secondary,
                                    fontSize: 13,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              _buildFacilityRow(
                                Icons.event_seat_outlined,
                                'Comfort Seats',
                              ),
                              const SizedBox(height: 13),
                              _buildFacilityRow(
                                Icons.access_time_rounded,
                                'On Time Guarantee',
                              ),
                              const SizedBox(height: 13),
                              _buildFacilityRow(
                                Icons.work_outline_rounded,
                                'Luggage Storage Space',
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // PRICE
                        _buildSectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Rincian Harga',
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 15),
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
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Jumlah kursi',
                                    style: TextStyle(
                                      color: secondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    '$_selectedSeatsCount kursi',
                                    style: const TextStyle(
                                      color: navy,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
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
                                  Text(
                                    totalPriceStr,
                                    style: const TextStyle(
                                      color: orange,
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // CHOOSE SEAT BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 50,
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
                              backgroundColor: blue,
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
                                  'Pilih Kursi',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 19,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE8EDF3),
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildFacilityRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2F8),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            size: 18,
            color: blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: navy,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
