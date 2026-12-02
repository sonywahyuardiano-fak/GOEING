
import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import 'detail_payment_screen.dart';
import '../../../models/bus_model.dart';
import '../../../services/supabase_service.dart';

class PaymentScreen extends StatefulWidget {
  final BusModel? bus;
  final List<String> selectedSeats;
  final double totalAmount;

  const PaymentScreen({
    super.key,
    this.bus,
    this.selectedSeats = const ['1A', '1B'],
    this.totalAmount = 200000.0,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  static const Color _navy = Color(0xFF1F3553);
  static const Color _blue = Color(0xFF5188B1);
  static const Color _orange = Color(0xFFF28A32);
  static const Color _background = Color(0xFFF4F7FB);

  String _selectedPaymentMethod = 'Credit Card';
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
      if (mounted) {
        setState(() => _isLoading = false);
      }
    } else {
      try {
        final buses = await SupabaseService.instance.getBuses();

        if (!mounted) return;

        if (buses.isNotEmpty) {
          _currentBus = buses.first;
        }

        setState(() => _isLoading = false);
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatPrice(double price) {
    return 'IDR ${price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: _background,
        body: Center(
          child: CircularProgressIndicator(color: _blue),
        ),
      );
    }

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
                      'Payment',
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

                    const SizedBox(height: 28),

                    // Payment Method Title
                    const Text(
                      'Payment Method',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _navy,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Choose your preferred payment method',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Credit Card
                    _buildPaymentCard(
                      title: 'Credit Card',
                      subtitle: 'Pay using your credit or debit card',
                      icon: Icons.credit_card_rounded,
                      isSelected: _selectedPaymentMethod == 'Credit Card',
                      onTap: () {
                        setState(() {
                          _selectedPaymentMethod = 'Credit Card';
                        });
                        _proceedToDetail();
                      },
                    ),

                    const SizedBox(height: 13),

                    // E-Wallet
                    _buildPaymentCard(
                      title: 'GoPay / E-Wallet',
                      subtitle: 'Pay using your digital wallet',
                      icon: Icons.account_balance_wallet_outlined,
                      isSelected: _selectedPaymentMethod == 'GoPay',
                      onTap: () {
                        setState(() {
                          _selectedPaymentMethod = 'GoPay';
                        });
                        _proceedToDetail();
                      },
                    ),

                    const SizedBox(height: 13),

                    // Bank Transfer
                    _buildPaymentCard(
                      title: 'Bank Transfer',
                      subtitle: 'BCA / Mandiri',
                      icon: Icons.account_balance_outlined,
                      isSelected: _selectedPaymentMethod == 'Bank Transfer',
                      onTap: () {
                        setState(() {
                          _selectedPaymentMethod = 'Bank Transfer';
                        });
                        _proceedToDetail();
                      },
                    ),

                    const SizedBox(height: 22),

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
                              'Your payment information is handled securely. '
                              'Please make sure your selected payment method is correct.',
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
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _proceedToDetail() {
    if (_currentBus == null) return;

    Navigator.push(
      context,
      AppPageRoute(
        name: AppRoutes.detailPayment,
        arguments: {
          ...busRouteData(_currentBus),
          'selectedSeats': widget.selectedSeats,
          'totalAmount': widget.totalAmount,
          'paymentMethod': _selectedPaymentMethod,
        },
        builder: (context) => DetailPaymentScreen(
          bus: _currentBus!,
          selectedSeats: widget.selectedSeats,
          totalAmount: widget.totalAmount,
          paymentMethod: _selectedPaymentMethod,
        ),
      ),
    );
  }

  Widget _buildPaymentCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: isSelected ? _blue : const Color(0xFFE5EAF0),
            width: isSelected ? 1.6 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _navy.withOpacity(0.035),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFEAF2F8)
                    : _background,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: _blue,
                size: 24,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.arrow_forward_ios_rounded,
              size: isSelected ? 21 : 16,
              color: isSelected ? _blue : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}
