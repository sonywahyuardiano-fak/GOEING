import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import '../../home/screens/booking_success_screen.dart';
import '../../../models/bus_model.dart';
import '../../../services/supabase_service.dart';

class DetailPaymentScreen extends StatefulWidget {
  final BusModel? bus;
  final List<String> selectedSeats;
  final double totalAmount;
  final String paymentMethod;

  const DetailPaymentScreen({
    super.key,
    this.bus,
    this.selectedSeats = const ['1A', '1B'],
    this.totalAmount = 200000.0,
    this.paymentMethod = 'Credit Card',
  });

  @override
  State<DetailPaymentScreen> createState() => _DetailPaymentScreenState();
}

class _DetailPaymentScreenState extends State<DetailPaymentScreen> {
  final _cardNumberController = TextEditingController(
    text: '4890 2345 6789 1234',
  );
  final _gopayPhoneController = TextEditingController(text: '081234567890');
  final _expMonthController = TextEditingController(text: '08');
  final _expYearController = TextEditingController(text: '2028');
  final _cardHolderController = TextEditingController();
  final _cvvController = TextEditingController(text: '569');

  bool _isProcessing = false;

  bool get _isGoPay => widget.paymentMethod.toLowerCase().contains('gopay');

  @override
  void initState() {
    super.initState();
    final user = SupabaseService.instance.currentUser;
    _cardHolderController.text = user?.namaLengkap ?? 'Penumpang';
    if (user?.nomorHp != null && user!.nomorHp!.trim().isNotEmpty) {
      _gopayPhoneController.text = user.nomorHp!.trim();
    }
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _gopayPhoneController.dispose();
    _expMonthController.dispose();
    _expYearController.dispose();
    _cardHolderController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  Future<void> _handlePayment() async {
    if (widget.bus == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data bus tidak valid.')));
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final accountOrPhone = _isGoPay
          ? (_gopayPhoneController.text.trim().isEmpty
                ? '081234567890'
                : _gopayPhoneController.text.trim())
          : (_cardNumberController.text.trim().isEmpty
                ? '4890 2345 6789 1234'
                : _cardNumberController.text.trim());
      final holder = _cardHolderController.text.trim().isEmpty
          ? 'Penumpang'
          : _cardHolderController.text.trim();

      // Dummy payment: selalu sukses berapapun saldonya
      final detail = '${widget.paymentMethod}: $accountOrPhone a/n $holder';

      await SupabaseService.instance.createBookingAndPayment(
        busId: widget.bus!.idBus,
        seatNumbers: widget.selectedSeats,
        totalAmount: widget.totalAmount,
        paymentMethod: widget.paymentMethod,
        paymentDetail: detail,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        AppPageRoute(
          name: AppRoutes.bookingSuccess,
          builder: (context) => const BookingSuccessScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pembayaran gagal: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPrice = widget.totalAmount;
    final totalPriceStr =
        'IDR ${totalPrice.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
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
                        'Payment Details',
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
              const SizedBox(height: 25),

              // Total Payment Card
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Payment (${widget.paymentMethod}):',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      totalPriceStr,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD97706),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14.0),
                      child: Divider(height: 1, thickness: 0.5),
                    ),
                    Text(
                      'Kursi: ${widget.selectedSeats.join(', ')}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Form Input Pembayaran
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isGoPay
                          ? 'Nomor HP GoPay'
                          : 'Card Number / Account Number',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _isGoPay
                          ? _gopayPhoneController
                          : _cardNumberController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: _isGoPay ? '0812xxxxxxxx' : null,
                        filled: true,
                        fillColor: const Color(0xFFF4F5F7),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    if (!_isGoPay) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Expiration Date',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _expMonthController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: const Color(0xFFF4F5F7),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _expYearController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: const Color(0xFFF4F5F7),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 16),
                    Text(
                      _isGoPay ? 'Nama Akun GoPay' : 'Card Holder / Atas Nama',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _cardHolderController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF4F5F7),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    if (!_isGoPay) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'CVV / Security Code',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: 140,
                        child: TextField(
                          controller: _cvvController,
                          obscureText: true,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF4F5F7),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Tombol Konfirmasi Bayar
              Center(
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _handlePayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5188B1),
                      disabledBackgroundColor: Colors.grey.shade300,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Bayar Sekarang ($totalPriceStr)',
                            style: const TextStyle(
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
}