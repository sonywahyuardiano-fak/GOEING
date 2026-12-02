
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
  static const Color navy = Color(0xFF18365B);
  static const Color blue = Color(0xFF5188B1);
  static const Color orange = Color(0xFFF28A32);
  static const Color background = Color(0xFFF4F7FB);

  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();

  DateTime _selectedDate = DateTime.now();

  late final Stream<List<BusModel>> _busStream;

  @override
  void initState() {
    super.initState();

    _busStream = SupabaseService.instance.streamBuses();

    _fromController.addListener(_refreshFilter);
    _toController.addListener(_refreshFilter);
  }

  void _refreshFilter() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _fromController.removeListener(_refreshFilter);
    _toController.removeListener(_refreshFilter);

    _fromController.dispose();
    _toController.dispose();

    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(
        const Duration(days: 30),
      ),
      lastDate: DateTime.now().add(
        const Duration(days: 365),
      ),
      helpText: 'Pilih Tanggal Keberangkatan',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: navy,
              onPrimary: Colors.white,
              onSurface: navy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Hapus Armada Bus',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus bus ${bus.nomorBus}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await SupabaseService.instance.deleteBus(bus.idBus);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bus ${bus.nomorBus} berhasil dihapus.'),
            backgroundColor: Colors.green,
          ),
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

  Widget _buildHeader() {
    return Row(
      children: [
        SizedBox(
          width: 40,
          child: IconButton(
            onPressed: () => navigateBack(
              context,
              fallbackRoute: AppRoutes.adminHome,
            ),
            icon: const Icon(
              Icons.arrow_back,
              color: blue,
              size: 25,
            ),
            padding: EdgeInsets.zero,
          ),
        ),
        Expanded(
          child: Center(
            child: Image.asset(
              'assets/images/logo.png',
              height: 42,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(width: 40),
      ],
    );
  }

  Widget _buildTextFieldBox({
    required String label,
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 3),
          TextField(
            controller: controller,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: navy,
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade400,
              ),
              contentPadding: EdgeInsets.zero,
              border: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateFilter() {
    return InkWell(
      onTap: _selectDate,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tanggal Keberangkatan',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _formatDate(_selectedDate),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: navy,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.calendar_today_outlined,
              color: blue,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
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
              const SizedBox(width: 10),
              Expanded(
                child: _buildTextFieldBox(
                  label: 'Tujuan',
                  controller: _toController,
                  hint: 'Filter tujuan...',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildDateFilter(),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required String message,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 40,
        horizontal: 20,
      ),
      child: Column(
        children: [
          Icon(
            Icons.directions_bus_outlined,
            size: 55,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusList() {
    return StreamBuilder<List<BusModel>>(
      stream: _busStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(45),
            child: Center(
              child: CircularProgressIndicator(
                color: navy,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return _buildEmptyState(
            message: 'Gagal memuat data bus: ${snapshot.error}',
          );
        }

        final allBuses = snapshot.data ?? [];

        final fromFilter =
            _fromController.text.trim().toLowerCase();

        final toFilter =
            _toController.text.trim().toLowerCase();

        final selectedDate = _formatDate(_selectedDate);

        final filteredBuses = allBuses.where((bus) {
          final matchFrom = fromFilter.isEmpty ||
              bus.asal.toLowerCase().contains(fromFilter);

          final matchTo = toFilter.isEmpty ||
              bus.tujuan.toLowerCase().contains(toFilter);

          final matchDate = bus.tanggal == selectedDate;

          return matchFrom && matchTo && matchDate;
        }).toList();

        if (filteredBuses.isEmpty) {
          return _buildEmptyState(
            message: allBuses.isEmpty
                ? 'Belum ada bus yang terdaftar.\nTambahkan armada baru melalui tombol di bawah.'
                : 'Tidak ada bus yang sesuai dengan filter pencarian.',
          );
        }

        return Column(
          children: filteredBuses.map((bus) {
            return _buildAdminBusCard(bus);
          }).toList(),
        );
      },
    );
  }

  Widget _buildAdminBusCard(BusModel bus) {
    final priceStr =
        'IDR ${bus.hargaTiket.toStringAsFixed(0).replaceAllMapped(
              RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
              (Match m) => '${m[1]}.',
            )}';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nomor bus dan jadwal
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  bus.nomorBus,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${bus.tanggal} | ${bus.waktu}',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          // Rute bus
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  const Icon(
                    Icons.trip_origin,
                    size: 15,
                    color: blue,
                  ),
                  Container(
                    width: 1,
                    height: 17,
                    color: Colors.grey.shade300,
                  ),
                  const Icon(
                    Icons.location_on,
                    size: 16,
                    color: orange,
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Asal: ${bus.asal}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tujuan: ${bus.tujuan}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(
              height: 1,
              thickness: 0.7,
            ),
          ),

          // Harga dan tombol aksi
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  priceStr,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD97706),
                  ),
                ),
              ),
              Wrap(
                spacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => _confirmDeleteBus(bus),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    tooltip: 'Hapus Bus',
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    onPressed: () => _navigateToEditBus(bus),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: blue,
                    ),
                    tooltip: 'Edit Bus',
                    visualDensity: VisualDensity.compact,
                  ),
                  ElevatedButton(
                    onPressed: () => _navigateToDetailBus(bus),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 19,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Detail',
                      style: TextStyle(
                        fontSize: 12,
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

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: navy,
        unselectedItemColor: Colors.black87,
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
            icon: Icon(
              Icons.person_outline_rounded,
              size: 28,
            ),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  Widget _buildAddBusButton() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: _navigateToAddBus,
          icon: const Icon(
            Icons.add,
            color: Colors.white,
            size: 22,
          ),
          label: const Text(
            'Tambah Bus',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: navy,
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              const SizedBox(height: 25),

              _buildFilterCard(),

              const SizedBox(height: 22),

              _buildBusList(),
            ],
          ),
        ),
      ),

      // Tombol tambah bus dipisahkan dari daftar.
      // Jadi tidak akan menutupi kartu bus.
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAddBusButton(),
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }
}
