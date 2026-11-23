import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import '../../home/screens/account_screen.dart';
import '../../home/screens/ticket_detail_screen.dart';
import '../../../models/booking_model.dart';
import '../../../services/supabase_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final int _currentIndex = 1;

  @override
  Widget build(BuildContext context) {
    final user = SupabaseService.instance.currentUser;
    final userId = user?.idUser ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Histori & Tiket Anda',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3B6291),
                ),
              ),
              const SizedBox(height: 25),

              if (userId.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30.0),
                    child: Text(
                      'Silakan login untuk melihat riwayat pemesanan.',
                    ),
                  ),
                )
              else
                StreamBuilder<List<BookingModel>>(
                  stream: SupabaseService.instance.streamUserBookings(userId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        !snapshot.hasData) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(40.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Gagal memuat histori: ${snapshot.error}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }

                    final bookings = snapshot.data ?? [];

                    if (bookings.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 50.0),
                          child: Column(
                            children: [
                              Icon(
                                Icons.airplane_ticket_outlined,
                                size: 64,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Belum ada tiket yang dipesan.',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: bookings.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 20),
                      itemBuilder: (context, index) {
                        final booking = bookings[index];
                        final bus = booking.bus;
                        final busName = bus?.nomorBus ?? 'Bus';
                        final dateStr = bus != null
                            ? '${bus.tanggal}, ${bus.waktu}'
                            : (booking.tanggalPesan
                                      ?.toString()
                                      .split('.')
                                      .first ??
                                  '-');
                        final seatsInfo = '${booking.jumlahKursi} Kursi';
                        final seatNums =
                            booking.nomorKursi != null &&
                                booking.nomorKursi!.isNotEmpty
                            ? 'Seat: ${booking.nomorKursi}'
                            : 'Kursi (${booking.jumlahKursi})';

                        return _buildHistoryCard(
                          context: context,
                          booking: booking,
                          dateTime: dateStr,
                          busName: busName,
                          busCode: bus?.nomorBus ?? '-',
                          seats: seatsInfo,
                          seatNumbers: seatNums,
                          status: booking.statusPemesanan,
                          onPressedDetails: () {
                            Navigator.push(
                              context,
                              AppPageRoute(
                                name: AppRoutes.ticketDetail,
                                arguments: bookingRouteData(booking),
                                builder: (context) =>
                                    TicketDetailScreen(booking: booking),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: const Color(0xFF3B6291),
          unselectedItemColor: Colors.black,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          backgroundColor: Colors.white,
          elevation: 0,
          onTap: (index) {
            if (index == 0) {
              Navigator.pop(context);
            } else if (index == 2) {
              Navigator.pushReplacement(
                context,
                AppPageRoute(
                  name: AppRoutes.account,
                  builder: (context) => const AccountScreen(),
                ),
              );
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.search, size: 28),
              label: 'Search',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.article_outlined, size: 28),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded, size: 28),
              label: 'Account',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard({
    required BuildContext context,
    required BookingModel booking,
    required String dateTime,
    required String busName,
    required String busCode,
    required String seats,
    required String seatNumbers,
    required String status,
    required VoidCallback onPressedDetails,
  }) {
    Color headerColor = const Color(0xFF5188B1);
    Widget statusBadge;

    if (status.toLowerCase().contains('refund disetujui')) {
      headerColor = Colors.green.shade700;
      statusBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.green.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'REFUND DISETUJUI',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.green.shade900,
          ),
        ),
      );
    } else if (status.toLowerCase().contains('refund diproses')) {
      headerColor = Colors.orange.shade800;
      statusBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.orange.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'REFUND DIPROSES',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.orange.shade900,
          ),
        ),
      );
    } else if (status.toLowerCase().contains('refund ditolak')) {
      headerColor = Colors.red.shade800;
      statusBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'REFUND DITOLAK',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.red.shade900,
          ),
        ),
      );
    } else if (status.toLowerCase() == 'completed') {
      headerColor = const Color(0xFF1F3553);
      statusBadge = Image.asset(
        'assets/images/don-removebg-preview 1.png',
        width: 65,
        height: 65,
        errorBuilder: (ctx, err, stack) => const Text('COMPLETED'),
      );
    } else {
      // Paid
      statusBadge = Image.asset(
        'assets/images/paid 1.png',
        width: 65,
        height: 65,
        errorBuilder: (ctx, err, stack) => const Text('PAID'),
      );
    }

    final totalStr =
        'IDR ${booking.totalPembayaran.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: headerColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dateTime,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Text(
                  totalStr,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        busName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3B6291),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        seats,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        seatNumbers,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 32,
                        child: ElevatedButton(
                          onPressed: onPressedDetails,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF5188B1),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Detail',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                statusBadge,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
