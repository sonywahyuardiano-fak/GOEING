import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import '../../home/screens/complete_booking_screen.dart';
import '../../../models/bus_model.dart';
import '../../../models/seat_model.dart';
import '../../../services/supabase_service.dart';

class ChooseSeatScreen extends StatefulWidget {
  final BusModel? bus;
  final int passengersCount;

  const ChooseSeatScreen({super.key, this.bus, this.passengersCount = 2});

  @override
  State<ChooseSeatScreen> createState() => _ChooseSeatScreenState();
}

class _ChooseSeatScreenState extends State<ChooseSeatScreen> {
  final Set<String> _selectedSeats = {};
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_currentBus == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pilih Kursi')),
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
                    onPressed: () =>
                        navigateBack(context, fallbackRoute: AppRoutes.home),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF5188B1),
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Pilih Kursi (${_currentBus!.nomorBus})',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3B6291),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                ],
              ),
              const SizedBox(height: 12),

              Center(
                child: Text(
                  'Pilih ${widget.passengersCount} kursi untuk perjalanan Anda',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ),
              const SizedBox(height: 24),

              // Realtime Stream of Seats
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
                    child: Column(
                      children: [
                        for (var r in _rows) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildSeatItem('1$r', seatMap['1$r']),
                              const SizedBox(width: 12),
                              _buildSeatItem('2$r', seatMap['2$r']),
                              const SizedBox(width: 40),
                              _buildSeatItem('3$r', seatMap['3$r']),
                              const SizedBox(width: 12),
                              _buildSeatItem('4$r', seatMap['4$r']),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        // Baris 4H
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(width: 42 + 12 + 42 + 40),
                            _buildSeatItem('4H', seatMap['4H']),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),

              // Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLegend(const Color(0xFFB0BEC5), 'Reserved'),
                  const SizedBox(width: 16),
                  _buildLegend(Colors.white, 'Available', isOutlined: true),
                  const SizedBox(width: 16),
                  _buildLegend(const Color(0xFF3B6291), 'Selected'),
                ],
              ),
              const SizedBox(height: 30),

              // Tombol Pesan
              Center(
                child: SizedBox(
                  width: 220,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _selectedSeats.isEmpty
                        ? null
                        : () {
                            if (_selectedSeats.length !=
                                widget.passengersCount) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Silakan pilih tepat ${widget.passengersCount} kursi (saat ini dipilih: ${_selectedSeats.length})',
                                  ),
                                ),
                              );
                              return;
                            }

                            Navigator.push(
                              context,
                              AppPageRoute(
                                name: AppRoutes.completeBooking,
                                arguments: {
                                  ...busRouteData(_currentBus),
                                  'selectedSeats': _selectedSeats.toList()
                                    ..sort(),
                                },
                                builder: (context) => CompleteBookingScreen(
                                  bus: _currentBus!,
                                  selectedSeats: _selectedSeats.toList()
                                    ..sort(),
                                ),
                              ),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5188B1),
                      disabledBackgroundColor: Colors.grey.shade300,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: Text(
                      'Lanjutkan (${_selectedSeats.length}/${widget.passengersCount})',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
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

  Widget _buildSeatItem(String seatNumber, SeatModel? seat) {
    final isSelected = _selectedSeats.contains(seatNumber);
    final isReserved = seat != null ? seat.isReserved : false;

    Color bgColor = Colors.white;
    Color textColor = Colors.black87;
    BorderSide borderSide = BorderSide(color: Colors.grey.shade300, width: 1.5);

    if (isReserved) {
      bgColor = Colors.grey.shade400;
      textColor = Colors.white;
      borderSide = BorderSide.none;
    } else if (isSelected) {
      bgColor = const Color(0xFF3B6291);
      textColor = Colors.white;
      borderSide = BorderSide.none;
    }

    return GestureDetector(
      onTap: () {
        if (isReserved) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Kursi $seatNumber sudah dipesan oleh penumpang lain.',
              ),
              duration: const Duration(seconds: 1),
            ),
          );
          return;
        }

        setState(() {
          if (isSelected) {
            _selectedSeats.remove(seatNumber);
          } else {
            if (_selectedSeats.length >= widget.passengersCount) {
              _selectedSeats.remove(_selectedSeats.first);
            }
            _selectedSeats.add(seatNumber);
          }
        });
      },
      child: Container(
        width: 42,
        height: 36,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.fromBorderSide(borderSide),
        ),
        alignment: Alignment.center,
        child: Text(
          seatNumber,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String label, {bool isOutlined = false}) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: isOutlined ? Border.all(color: Colors.grey.shade400) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
