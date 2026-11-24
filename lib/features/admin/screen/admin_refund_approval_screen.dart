import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import 'admin_refund_success_screen.dart';
import '../../../models/booking_model.dart';
import '../../../services/supabase_service.dart';

class AdminRefundApprovalScreen extends StatefulWidget {
  const AdminRefundApprovalScreen({super.key});

  @override
  State<AdminRefundApprovalScreen> createState() =>
      _AdminRefundApprovalScreenState();
}

class _AdminRefundApprovalScreenState extends State<AdminRefundApprovalScreen> {
  int _selectedTab = 0; // 0: Menunggu, 1: Disetujui, 2: Ditolak
  bool _isProcessing = false;

  Future<void> _approveRefund(BookingModel booking) async {
    setState(() => _isProcessing = true);
    try {
      await SupabaseService.instance.updateBookingStatus(
        booking.idBooking,
        'Refund Disetujui',
        busId: booking.busId,
        seatNumbers: booking.nomorKursi,
      );

      if (!mounted) return;

      Navigator.push(
        context,
        AppPageRoute(
          name: AppRoutes.adminRefundSuccess,
          builder: (context) => const AdminRefundSuccessScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyetujui refund: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _rejectRefund(BookingModel booking) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tolak Refund'),
        content: const Text(
          'Apakah Anda yakin ingin menolak pengajuan refund tiket ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Tolak Refund',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isProcessing = true);
    try {
      await SupabaseService.instance.updateBookingStatus(
        booking.idBooking,
        'Refund Ditolak',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengajuan refund telah ditolak.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menolak refund: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      fallbackRoute: AppRoutes.adminHome,
                    ),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF3B6291),
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Persetujuan Refund Tiket',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3B6291),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Padding(
                padding: EdgeInsets.only(left: 32.0),
                child: Text(
                  'Verifikasi pengajuan pembatalan kursi & pencairan dana penumpang.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),

              // Realtime Stream of All Bookings
              StreamBuilder<List<BookingModel>>(
                stream: SupabaseService.instance.streamAllBookings(),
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

                  final all = snapshot.data ?? [];
                  final pending = all
                      .where((b) => b.statusPemesanan == 'Refund Diproses')
                      .toList();
                  final approved = all
                      .where((b) => b.statusPemesanan == 'Refund Disetujui')
                      .toList();
                  final rejected = all
                      .where((b) => b.statusPemesanan == 'Refund Ditolak')
                      .toList();

                  final List<BookingModel> activeList;
                  if (_selectedTab == 0) {
                    activeList = pending;
                  } else if (_selectedTab == 1) {
                    activeList = approved;
                  } else {
                    activeList = rejected;
                  }

                  return Column(
                    children: [
                      // Tabs
                      Row(
                        children: [
                          _buildTopTab('Menunggu (${pending.length})', 0),
                          const SizedBox(width: 8),
                          _buildTopTab('Disetujui (${approved.length})', 1),
                          const SizedBox(width: 8),
                          _buildTopTab('Ditolak (${rejected.length})', 2),
                        ],
                      ),
                      const SizedBox(height: 20),

                      if (activeList.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40.0),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.assignment_turned_in_outlined,
                                  size: 50,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _selectedTab == 0
                                      ? 'Tidak ada pengajuan refund yang sedang menunggu persetujuan.'
                                      : _selectedTab == 1
                                      ? 'Belum ada refund yang disetujui.'
                                      : 'Belum ada refund yang ditolak.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: activeList.length,
                          itemBuilder: (context, index) {
                            final booking = activeList[index];
                            return _buildRefundCard(booking);
                          },
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopTab(String label, int index) {
    bool isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF1F3553)
                : const Color(0xFFF9FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? const Color(0xFF1F3553) : Colors.black12,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRefundCard(BookingModel booking) {
    final bus = booking.bus;
    final user = booking.user;
    final userName = user?.namaLengkap ?? 'Penumpang';
    final userPhone = user?.nomorHp ?? '-';
    final userEmail = user?.email ?? '-';
    final busName = bus?.nomorBus ?? 'Bus';
    final totalPayment = booking.totalPembayaran;
    final refundAmount = totalPayment * 0.8;
    final refundReason = booking.refundReason?.trim().isNotEmpty == true
        ? booking.refundReason!.trim()
        : 'Belum dicatat';
    final refundChannel = booking.refundChannel?.trim().isNotEmpty == true
        ? booking.refundChannel!.trim()
        : 'Belum dicatat';

    final refundStr =
        'IDR ${refundAmount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
    final totalStr =
        'IDR ${totalPayment.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ID: #${booking.idBooking.substring(0, 8).toUpperCase()}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: booking.statusPemesanan == 'Refund Diproses'
                      ? Colors.orange.shade100
                      : booking.statusPemesanan == 'Refund Disetujui'
                      ? Colors.green.shade100
                      : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  booking.statusPemesanan.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: booking.statusPemesanan == 'Refund Diproses'
                        ? Colors.orange.shade900
                        : booking.statusPemesanan == 'Refund Disetujui'
                        ? Colors.green.shade900
                        : Colors.red.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // User & Trip Info
          Text(
            'Penumpang: $userName ($userEmail)',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            'Nomor HP: $userPhone',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 2),
          Text(
            'Armada: $busName | Kursi: ${booking.nomorKursi ?? '-'}',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alasan Pengajuan Refund',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(refundReason, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 6),
                Text(
                  'Kanal pengembalian: $refundChannel',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Tiket: $totalStr',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              Text(
                'Estimasi Refund: $refundStr',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD97706),
                ),
              ),
            ],
          ),

          if (booking.statusPemesanan == 'Refund Diproses') ...[
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isProcessing
                        ? null
                        : () => _rejectRefund(booking),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _isProcessing
                        ? null
                        : () => _approveRefund(booking),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Setujui & Refund',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
