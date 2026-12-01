import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import 'refund_success_screen.dart';
import '../../../models/booking_model.dart';
import '../../../services/supabase_service.dart';

class RefundScreen extends StatefulWidget {
  final BookingModel? booking;

  const RefundScreen({super.key, this.booking});

  @override
  State<RefundScreen> createState() => _RefundScreenState();
}

class _RefundScreenState extends State<RefundScreen> {
  String _selectedReason = 'Perubahan Rencana Perjalanan';
  String _selectedRefundChannel = 'GoPay (Kanal Asal)';
  bool _isSubmitting = false;

  double _resolveRefundPercentage(BookingModel? booking) {
    final bus = booking?.bus;
    if (bus == null || bus.tanggal.trim().isEmpty) {
      return 0.8; // Default H-2 (80%) jika tanggal bus belum ada
    }

    try {
      final datePart = DateTime.tryParse(bus.tanggal.trim());
      if (datePart == null) return 0.8;

      var departure = DateTime(
        datePart.year,
        datePart.month,
        datePart.day,
        8,
        0,
      );
      final timeMatch = RegExp(
        r'(\d{1,2})[:.](\d{2})',
      ).firstMatch(bus.waktu);
      if (timeMatch != null) {
        final hour = int.tryParse(timeMatch.group(1) ?? '8') ?? 8;
        final minute = int.tryParse(timeMatch.group(2) ?? '0') ?? 0;
        departure = DateTime(
          datePart.year,
          datePart.month,
          datePart.day,
          hour,
          minute,
        );
      }

      final diffHours = departure.difference(DateTime.now()).inHours;
      if (diffHours >= 48) return 0.8;
      if (diffHours >= 24) return 0.5;
      if (diffHours < 12) return 0.0;
      return 0.5;
    } catch (_) {
      return 0.8;
    }
  }

  Future<void> _submitRefund() async {
    if (widget.booking == null) return;

    setState(() => _isSubmitting = true);
    try {
      await SupabaseService.instance.updateBookingStatus(
        widget.booking!.idBooking,
        'Refund Diproses',
        busId: widget.booking!.busId,
        seatNumbers: widget.booking!.nomorKursi,
        refundReason: _selectedReason,
        refundChannel: _selectedRefundChannel,
        releaseSeats: false,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        AppPageRoute(
          name: AppRoutes.refundSuccess,
          builder: (context) => const RefundSuccessScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengajukan refund: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final totalPayment = booking?.totalPembayaran ?? 200000.0;
    final refundPercentage = _resolveRefundPercentage(booking);
    final refundPercentLabel = '${(refundPercentage * 100).toStringAsFixed(0)}%';
    final refundAmount = totalPayment * refundPercentage;
    final refundStr =
        'IDR ${refundAmount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
    final totalStr =
        'IDR ${totalPayment.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
    final seatStr = booking?.nomorKursi ?? '-';
    final busName = booking?.bus?.nomorBus ?? 'Bus';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () =>
                    navigateBack(context, fallbackRoute: AppRoutes.home),
                icon: const Icon(Icons.arrow_back, color: Color(0xFF5188B1)),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(height: 16),

              const Text(
                'Refund & Pembatalan',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Proses pembatalan resmi tiket bus armada $busName.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),

              // Ketentuan Refund
              Container(
                padding: const EdgeInsets.all(14),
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
                        Row(
                          children: const [
                            Icon(
                              Icons.receipt_long,
                              size: 18,
                              color: Color(0xFF5188B1),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Ketentuan Refund GOEING',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Resmi',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildRuleItem(
                          'H-2 atau Lebih',
                          '80%',
                          'Pengembalian',
                          Colors.green,
                        ),
                        _buildRuleItem(
                          'H-1 Berangkat',
                          '50%',
                          'Separuh Dana',
                          Colors.orange,
                        ),
                        _buildRuleItem('< 12 Jam', '0%', 'Hangus', Colors.red),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Ringkasan Pengembalian
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ringkasan Dana Pengembalian',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pembayaran Tiket:',
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                        Text(
                          totalStr,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Persentase Kebijakan:',
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                        Text(
                          refundPercentLabel,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: refundPercentage > 0
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Dana Yang Dikembalikan:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          refundStr,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD97706),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Alasan Pembatalan
              const Text(
                'Alasan Pembatalan',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildReasonRadio(
                'Perubahan Rencana Perjalanan',
                'Jadwal saya berubah',
                Icons.edit_calendar,
              ),
              const SizedBox(height: 8),
              _buildReasonRadio(
                'Kendala Pribadi / Medis',
                'Kondisi darurat tidak memungkinkan bepergian',
                Icons.medical_services_outlined,
              ),
              const SizedBox(height: 8),
              _buildReasonRadio(
                'Lainnya',
                'Alasan pembatalan lainnya',
                Icons.help_outline,
              ),
              const SizedBox(height: 16),

              // Saluran Pengembalian
              const Text(
                'Saluran Tujuan Pengembalian',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildChannelOption(
                'GoPay (Kanal Asal)',
                'Instan ke akun terdaftar',
                'Instan',
                true,
              ),
              const SizedBox(height: 8),
              _buildChannelOption(
                'Transfer Bank',
                '1-2 Hari Kerja ke Rekening',
                '1-2 Hari',
                false,
              ),
              const SizedBox(height: 16),

              Text(
                'Catatan: Kursi Anda ($seatStr) akan otomatis diproses untuk pembatalan setelah disetujui admin.',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 20),

              // Tombol Submit
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitRefund,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB44C00),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Ajukan Pengembalian Dana ($refundStr)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: const Text('Batal & Simpan Tiket'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRuleItem(
    String time,
    String percentage,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Text(time, style: TextStyle(fontSize: 9, color: Colors.grey.shade600)),
        const SizedBox(height: 2),
        Text(
          percentage,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildReasonRadio(String title, String subtitle, IconData icon) {
    bool isSelected = _selectedReason == title;
    return GestureDetector(
      onTap: () => setState(() => _selectedReason = title),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.blue.shade50.withOpacity(0.6)
              : const Color(0xFFF9FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF5188B1) : Colors.black12,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected
                  ? const Color(0xFF5188B1)
                  : Colors.grey.shade600,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? const Color(0xFF3B6291)
                          : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: title,
              groupValue: _selectedReason,
              activeColor: const Color(0xFF5188B1),
              onChanged: (val) => setState(() => _selectedReason = val!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChannelOption(
    String name,
    String detail,
    String badgeText,
    bool isSelected,
  ) {
    bool selected = _selectedRefundChannel == name;
    return GestureDetector(
      onTap: () => setState(() => _selectedRefundChannel = name),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF5188B1) : Colors.black12,
            width: selected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.account_balance_wallet,
              size: 20,
              color: Color(0xFF5188B1),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: badgeText == 'Instan'
                              ? Colors.green.shade100
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: badgeText == 'Instan'
                                ? Colors.green.shade800
                                : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: name,
              groupValue: _selectedRefundChannel,
              activeColor: const Color(0xFF5188B1),
              onChanged: (val) => setState(() => _selectedRefundChannel = val!),
            ),
          ],
        ),
      ),
    );
  }
}