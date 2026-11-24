import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import 'admin_add_edit_bus_screen.dart';
import 'admin_bus_detail.dart';
import 'admin_account_screen.dart';
import '../../../models/bus_model.dart';
import '../../../services/supabase_service.dart';

class AdminBusListScreen extends StatefulWidget {
  const AdminBusListScreen({super.key});

  @override
  State<AdminBusListScreen> createState() => _AdminBusListScreenState();
}

class _AdminBusListScreenState extends State<AdminBusListScreen> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fromController.addListener(() => setState(() {}));
    _toController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _navigateToAddBus() {
    Navigator.push(
      context,
      AppPageRoute(
        name: AppRoutes.adminAddEditBus,
        builder: (context) => const AdminAddEditBusScreen(),
      ),
    );
  }

  void _navigateToEditBus(BusModel bus) {
    Navigator.push(
      context,
      AppPageRoute(
        name: AppRoutes.adminAddEditBus,
        arguments: busRouteData(bus),
        builder: (context) => AdminAddEditBusScreen(bus: bus),
      ),
    );
  }

  void _navigateToDetailBus(BusModel bus) {
    Navigator.push(
      context,
      AppPageRoute(
        name: AppRoutes.adminBusDetail,
        arguments: busRouteData(bus),
        builder: (context) => BusDetailScreen(bus: bus),
      ),
    );
  }

  Future<void> _confirmDeleteBus(BusModel bus) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Armada Bus'),
        content: Text('Apakah Anda yakin ingin menghapus bus ${bus.nomorBus}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await SupabaseService.instance.deleteBus(bus.idBus);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Bus ${bus.nomorBus} berhasil dihapus.')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus bus: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddBus,
        backgroundColor: const Color(0xFF1F3553),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah Bus', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => navigateBack(
                      context,
                      fallbackRoute: AppRoutes.adminHome,
                    ),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF5188B1),
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Expanded(
                    child: Center(
                      child: Image.asset(
                        'assets/images/logo.png',
                        height: 35,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                ],
              ),
              const SizedBox(height: 20),

              // Filter Box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextFieldBox(
                            label: 'Asal',
                            controller: _fromController,
                            hint: 'Filter asal...',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildTextFieldBox(
                            label: 'Tujuan',
                            controller: _toController,
                            hint: 'Filter tujuan...',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _selectDate,
                      child: _buildActionBox(
                        label: 'Tanggal',
                        value:
                            '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                        icon: Icons.calendar_today_outlined,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Realtime Stream of Buses for Admin
              StreamBuilder<List<BusModel>>(
                stream: SupabaseService.instance.streamBuses(),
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
                        'Gagal memuat bus: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  final allBuses = snapshot.data ?? [];
                  final fromFilter = _fromController.text.trim().toLowerCase();
                  final toFilter = _toController.text.trim().toLowerCase();

                  final filteredBuses = allBuses.where((bus) {
                    final matchFrom =
                        fromFilter.isEmpty ||
                        bus.asal.toLowerCase().contains(fromFilter);
                    final matchTo =
                        toFilter.isEmpty ||
                        bus.tujuan.toLowerCase().contains(toFilter);
                    return matchFrom && matchTo;
                  }).toList();

                  if (filteredBuses.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.directions_bus_outlined,
                              size: 60,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              allBuses.isEmpty
                                  ? 'Belum ada bus terdaftar di database.\nTekan tombol "+ Tambah Bus" di bawah untuk menambahkan armada baru.'
                                  : 'Tidak ada bus yang sesuai dengan filter pencarian.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredBuses.length,
                    itemBuilder: (context, index) {
                      final bus = filteredBuses[index];
                      return _buildAdminBusCard(bus);
                    },
                  );
                },
              ),
              const SizedBox(height: 70), // Spasi untuk FAB
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: BottomNavigationBar(
          currentIndex: 1,
          selectedItemColor: const Color(0xFF1F3553),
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
                  name: AppRoutes.adminAccount,
                  builder: (context) => const AdminAccountScreen(),
                ),
              );
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined, size: 28),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.directions_bus, size: 28),
              label: 'Bus',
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

  Widget _buildAdminBusCard(BusModel bus) {
    final priceStr =
        'IDR ${bus.hargaTiket.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          bus.nomorBus,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F3553),
                          ),
                        ),
                        Text(
                          '${bus.tanggal} | ${bus.waktu}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Asal: ${bus.asal}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tujuan: ${bus.tujuan}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(height: 1, thickness: 0.5),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                priceStr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD97706),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => _confirmDeleteBus(bus),
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: 'Hapus Bus',
                  ),
                  IconButton(
                    onPressed: () => _navigateToEditBus(bus),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: Color(0xFF5188B1),
                    ),
                    tooltip: 'Edit Bus',
                  ),
                  ElevatedButton(
                    onPressed: () => _navigateToDetailBus(bus),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1F3553),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'Detail',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextFieldBox({
    required String label,
    required TextEditingController controller,
    String hint = '',
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          TextField(
            controller: controller,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              border: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBox({
    required String label,
    required String value,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          if (icon != null) Icon(icon, size: 18, color: Colors.grey.shade600),
        ],
      ),
    );
  }
}
