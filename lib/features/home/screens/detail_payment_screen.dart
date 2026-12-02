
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
  static const Color _navy = Color(0xFF1F3553);
  static const Color _blue = Color(0xFF5188B1);
  static const Color _orange = Color(0xFFF28A32);
  static const Color _background = Color(0xFFF4F7FB);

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

  bool get _isBankTransfer =>
      widget.paymentMethod.toLowerCase().contains('bank');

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

  String _formatPrice(double price) {
    return 'IDR ${price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )}';
  }

  Future<void> _handlePayment() async {
    if (widget.bus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data bus tidak valid.'),
        ),
      );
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

      // Dummy payment: selalu sukses berapapun saldonya.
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
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPriceStr = _formatPrice(widget.totalAmount);

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => navigateBack(
                      context,
                      fallbackRoute: AppRoutes.home,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: _navy,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Payment Details',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _navy,
                      ),
                    ),
                  ),
                  const SizedBox(width: 42),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Payment Summary
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: _navy,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: const Icon(
                                  Icons.receipt_long_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Payment Summary',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          Text(
                            'Total Payment',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),

                          const SizedBox(height: 7),

                          Text(
                            totalPriceStr,
                            style: const TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: _orange,
                            ),
                          ),

                          const SizedBox(height: 18),

                          Divider(
                            color: Colors.white.withOpacity(0.2),
                            height: 1,
                          ),

                          const SizedBox(height: 16),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Payment Method',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  widget.paymentMethod,
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Selected Seats',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              ),
                              Text(
                                '${widget.selectedSeats.length} Seats',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),

                          if (widget.selectedSeats.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 7,
                              runSpacing: 7,
                              children: widget.selectedSeats.map((seat) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    seat,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Form Title
                    const Text(
                      'Payment Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _navy,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Complete your payment details below',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Payment Form
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFE5EAF0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel(
                            _isGoPay
                                ? 'Nomor HP GoPay'
                                : _isBankTransfer
                                    ? 'Nomor Rekening'
                                    : 'Card Number',
                          ),

                          const SizedBox(height: 8),

                          _buildTextField(
                            controller: _isGoPay
                                ? _gopayPhoneController
                                : _cardNumberController,
                            hintText: _isGoPay
                                ? '0812xxxxxxxx'
                                : _isBankTransfer
                                    ? 'Masukkan nomor rekening'
                                    : 'Masukkan nomor kartu',
                            keyboardType: TextInputType.number,
                            prefixIcon: _isGoPay
                                ? Icons.phone_android_rounded
                                : _isBankTransfer
                                    ? Icons.account_balance_rounded
                                    : Icons.credit_card_rounded,
                          ),

                          if (!_isGoPay && !_isBankTransfer) ...[
                            const SizedBox(height: 18),

                            _buildFieldLabel('Expiration Date'),

                            const SizedBox(height: 8),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    controller: _expMonthController,
                                    hintText: 'MM',
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildTextField(
                                    controller: _expYearController,
                                    hintText: 'YYYY',
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),
                          ],

                          const SizedBox(height: 18),

                          _buildFieldLabel(
                            _isGoPay
                                ? 'Nama Akun GoPay'
                                : 'Account Holder / Atas Nama',
                          ),

                          const SizedBox(height: 8),

                          _buildTextField(
                            controller: _cardHolderController,
                            hintText: 'Masukkan nama pemilik akun',
                            prefixIcon: Icons.person_outline_rounded,
                          ),

                          if (!_isGoPay && !_isBankTransfer) ...[
                            const SizedBox(height: 18),

                            _buildFieldLabel('CVV / Security Code'),

                            const SizedBox(height: 8),

                            SizedBox(
                              width: 150,
                              child: _buildTextField(
                                controller: _cvvController,
                                hintText: 'CVV',
                                obscureText: true,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Security Information
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2F8),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            color: _blue,
                            size: 20,
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              'Pastikan informasi pembayaran yang kamu masukkan '
                              'sudah benar sebelum melanjutkan.',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: _navy.withOpacity(0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Confirm Payment Button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isProcessing ? null : _handlePayment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _blue,
                          disabledBackgroundColor: Colors.grey.shade300,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: _isProcessing
                            ? const SizedBox(
                                width: 23,
                                height: 23,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.lock_rounded,
                                    color: Colors.white,
                                    size: 17,
                                  ),
                                  const SizedBox(width: 9),
                                  Flexible(
                                    child: Text(
                                      'Bayar Sekarang • $totalPriceStr',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: _navy,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    String? hintText,
    TextInputType keyboardType = TextInputType.text,
    IconData? prefixIcon,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: 13,
          color: Colors.grey.shade400,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(
                prefixIcon,
                size: 19,
                color: _blue,
              )
            : null,
        filled: true,
        fillColor: _background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFFE5EAF0),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: _blue,
            width: 1.3,
          ),
        ),
      ),
    );
  }
}
