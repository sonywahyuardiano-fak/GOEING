import 'package:flutter/material.dart';
import '../../../models/bus_model.dart';
import '../../../models/seat_model.dart';
import '../../../services/supabase_service.dart';
import '../../../utils/app_routes.dart';

class AdminSeatLayoutScreen extends StatefulWidget {
  final BusModel? bus;

  const AdminSeatLayoutScreen({super.key, this.bus});

  @override
  State<AdminSeatLayoutScreen> createState() => _AdminSeatLayoutScreenState();
}

class _AdminSeatLayoutScreenState extends State<AdminSeatLayoutScreen> {
  final List<String> _rows = ['A', 'B', 'C', 'D', 'E', 'F', 'G'];
  BusModel? _currentBus;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initBus();
  }

  Future<void> _initBus() async {
    if (widget.bus != null) {
      _currentBus = widget.bus;
      await SupabaseService.instance.generateSeatsForBus(_currentBus!.idBus);
      setState(() => _isLoading = false);
    } else {
      final buses = await SupabaseService.instance.getBuses();
      if (buses.isNotEmpty) {
        _currentBus = buses.first;
        await SupabaseService.instance.generateSeatsForBus(_currentBus!.idBus);
      }
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleSeatStatus(SeatModel seat) async {
    final newStatus = seat.isAvailable ? 'reserved' : 'available';
    try {
      await SupabaseService.instance.updateSeatStatus(seat.idKursi, newStatus);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status kursi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_currentBus == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Denah Kursi Bus')),
        body: const Center(child: Text('Data bus tidak ditemukan.')),
      );
    }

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
                    onPressed: () => navigateBack(
                      context,
                      fallbackRoute: AppRoutes.adminBusList,
                    ),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF3B6291),
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Denah Kursi ${_currentBus!.nomorBus}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3B6291),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Petunjuk
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black12),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.touch_app_outlined,
                      size: 20,
                      color: Color(0xFF5188B1),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Ketuk pada kotak kursi untuk mengubah status (Tersedia / Terisi). Perubahan tersimpan otomatis realtime ke database.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // Denah Kursi Realtime
              StreamBuilder<List<SeatModel>>(
                stream: SupabaseService.instance.streamSeats(
                  _currentBus!.idBus,
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final seats = snapshot.data ?? [];
                  final seatMap = {for (var s in seats) s.nomorKursi: s};

                  return Center(
                    child: SizedBox(
                      width: 300,
                      child: Column(
                        children: [
                          for (var r in _rows) ...[
                            _buildSeatRow([
                              '1$r',
                              '2$r',
                              '',
                              '3$r',
                              '4$r',
                            ], seatMap),
                            const SizedBox(height: 16),
                          ],
                          // Baris Ekstra 4H
                          _buildSeatRow(['', '', '', '', '4H'], seatMap),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),

              // Legend
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildLegendItem(
                      Colors.white,
                      'Tersedia (Available)',
                      hasBorder: true,
                    ),
                    _buildLegendItem(
                      const Color(0xFF1F3553),
                      'Terisi (Reserved)',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeatRow(List<String> seatCodes, Map<String, SeatModel> seatMap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: seatCodes.map((code) {
        if (code.isEmpty) {
          return const SizedBox(width: 40); // Lorong
        }

        final seat = seatMap[code];
        final isAvailable = seat != null ? seat.isAvailable : true;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6.0),
          child: GestureDetector(
            onTap: seat != null ? () => _toggleSeatStatus(seat) : null,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: isAvailable ? Colors.white : const Color(0xFF1F3553),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isAvailable
                      ? const Color(0xFFB0BEC5)
                      : const Color(0xFF1F3553),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                code,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isAvailable ? const Color(0xFF1F3553) : Colors.white,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLegendItem(Color color, String label, {bool hasBorder = false}) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: hasBorder
                ? Border.all(color: const Color(0xFFB0BEC5), width: 1.5)
                : null,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
