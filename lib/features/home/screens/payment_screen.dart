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
      setState(() => _isLoading = false);
    } else {
      final buses = await SupabaseService.instance.getBuses();
      if (buses.isNotEmpty) {
        _currentBus = buses.first;
      }
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final totalPrice = widget.totalAmount;
    final totalPriceStr =
        'IDR ${totalPrice.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';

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
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Payment',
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

              // Card Ringkasan Total Pembayaran
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFC),
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Payment:',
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
                      'Pilih salah satu metode pembayaran di bawah',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              const Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 15),

              // Opsi 1: Credit Card
              _buildPaymentCard(
                title: 'Credit Card',
                icon: Icons.credit_card,
                isSelected: _selectedPaymentMethod == 'Credit Card',
                onTap: () {
                  setState(() => _selectedPaymentMethod = 'Credit Card');
                  _proceedToDetail();
                },
              ),
              const SizedBox(height: 12),

              // Opsi 2: GoPay / E-Wallet
              _buildPaymentCard(
                title: 'GoPay / E-Wallet',
                icon: Icons.account_balance_wallet_outlined,
                isSelected: _selectedPaymentMethod == 'GoPay',
                onTap: () {
                  setState(() => _selectedPaymentMethod = 'GoPay');
                  _proceedToDetail();
                },
              ),
              const SizedBox(height: 12),

              // Opsi 3: Bank Transfer
              _buildPaymentCard(
                title: 'Bank Transfer (BCA / Mandiri)',
                icon: Icons.account_balance_outlined,
                isSelected: _selectedPaymentMethod == 'Bank Transfer',
                onTap: () {
                  setState(() => _selectedPaymentMethod = 'Bank Transfer');
                  _proceedToDetail();
                },
              ),
            ],
          ),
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
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF0F4F8) : const Color(0xFFF9FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF5188B1) : Colors.black12,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF5188B1), size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
