
import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import '../../admin/screen/admin_bus_detail.dart';
import '../../../models/bus_model.dart';
import '../../../services/supabase_service.dart';

class AdminAddEditBusScreen extends StatefulWidget {
  final BusModel? bus;

  const AdminAddEditBusScreen({super.key, this.bus});

  @override
  State<AdminAddEditBusScreen> createState() =>
      _AdminAddEditBusScreenState();
}

class _AdminAddEditBusScreenState
    extends State<AdminAddEditBusScreen> {
  final TextEditingController _busNameController =
      TextEditingController();
  final TextEditingController _fromController =
      TextEditingController();
  final TextEditingController _toController =
      TextEditingController();
  final TextEditingController _timeController =
      TextEditingController();
  final TextEditingController _descriptionController =
      TextEditingController();
  final TextEditingController _priceController =
      TextEditingController();

  bool _isSaving = false;

  bool get _isEditing => widget.bus != null;

  // Warna mengikuti tema GOEING
  static const Color navy = Color(0xFF18365B);
  static const Color blue = Color(0xFF5188B1);
  static const Color orange = Color(0xFFF28A32);
  static const Color background = Color(0xFFF4F7FB);
  static const Color lightBlue = Color(0xFFEDF4FA);

  @override
  void initState() {
    super.initState();

    if (_isEditing) {
      final bus = widget.bus!;

      _busNameController.text = bus.nomorBus;
      _fromController.text = bus.asal;
      _toController.text = bus.tujuan;
      _timeController.text = bus.waktu;
      _priceController.text =
          bus.hargaTiket.toStringAsFixed(0);
      _descriptionController.text =
          bus.deskripsiFasilitas ?? '';
    } else {
      _timeController.text = '08:00';
      _priceController.text = '150000';
    }
  }

  @override
  void dispose() {
    _busNameController.dispose();
    _fromController.dispose();
    _toController.dispose();
    _timeController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  String _getTodayDate() {
    final now = DateTime.now();

    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _selectTime() async {
    final currentTime = _timeController.text.split(':');

    final initialTime = currentTime.length == 2
        ? TimeOfDay(
            hour: int.tryParse(currentTime[0]) ?? 8,
            minute: int.tryParse(currentTime[1]) ?? 0,
          )
        : const TimeOfDay(hour: 8, minute: 0);

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: navy,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _timeController.text =
            '${picked.hour.toString().padLeft(2, '0')}:'
            '${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _saveBus() async {
    final busName = _busNameController.text.trim();
    final asal = _fromController.text.trim();
    final tujuan = _toController.text.trim();
    final waktu = _timeController.text.trim();

    final tanggal = _isEditing
        ? widget.bus!.tanggal
        : _getTodayDate();

    final priceStr = _priceController.text
        .trim()
        .replaceAll(RegExp(r'[^\d.]'), '');

    final price = double.tryParse(priceStr) ?? 0.0;
    final deskripsi = _descriptionController.text.trim();

    if (busName.isEmpty ||
        asal.isEmpty ||
        tujuan.isEmpty ||
        waktu.isEmpty) {
      _showMessage(
        'Nomor Bus, Asal, Tujuan, dan Waktu wajib diisi.',
      );
      return;
    }

    if (price <= 0) {
      _showMessage('Harga tiket harus lebih dari 0.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (_isEditing) {
        await SupabaseService.instance.updateBus(
          idBus: widget.bus!.idBus,
          nomorBus: busName,
          asal: asal,
          tujuan: tujuan,
          tanggal: tanggal,
          waktu: waktu,
          hargaTiket: price,
          deskripsiFasilitas: deskripsi,
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Armada bus berhasil diperbarui!'),
            backgroundColor: blue,
          ),
        );

        Navigator.pop(context);
      } else {
        final newBus =
            await SupabaseService.instance.addBus(
          nomorBus: busName,
          asal: asal,
          tujuan: tujuan,
          tanggal: tanggal,
          waktu: waktu,
          hargaTiket: price,
          deskripsiFasilitas: deskripsi,
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Bus ${newBus.nomorBus} berhasil ditambahkan!',
            ),
            backgroundColor: blue,
          ),
        );

        Navigator.pushReplacement(
          context,
          AppPageRoute(
            name: AppRoutes.busDetail,
            arguments: busRouteData(newBus),
            builder: (context) =>
                BusDetailScreen(bus: newBus),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      _showMessage('Gagal menyimpan bus: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              isError ? Colors.red.shade700 : navy,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  _buildBusBanner(),
                  _buildForm(),
                  _buildSaveButton(),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 13,
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => navigateBack(
              context,
              fallbackRoute: AppRoutes.adminBusList,
            ),
            borderRadius: BorderRadius.circular(12),
            child: const Padding(
              padding: EdgeInsets.all(7),
              child: Icon(
                Icons.arrow_back_rounded,
                color: blue,
                size: 24,
              ),
            ),
          ),
          Expanded(
            child: Text(
              _isEditing
                  ? 'Edit Armada Bus'
                  : 'Tambah Armada Bus',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: navy,
              ),
            ),
          ),
          const SizedBox(width: 38),
        ],
      ),
    );
  }

  // BANNER GAMBAR BUS
  Widget _buildBusBanner() {
    return Container(
      height: 180,
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: lightBlue,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/byd-adl-enviro200ev-2-resized 1.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) {
              return Container(
                color: lightBlue,
                child: const Icon(
                  Icons.directions_bus_rounded,
                  color: blue,
                  size: 75,
                ),
              );
            },
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  navy.withOpacity(0.75),
                  Colors.transparent,
                ],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'GOEING TRANSPORT',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _isEditing
                      ? 'Perbarui informasi armada'
                      : 'Kelola armada perjalananmu',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // FORM CONTAINER
  Widget _buildForm() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE9EFF5),
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withOpacity(0.045),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi Armada',
            style: TextStyle(
              color: navy,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Lengkapi informasi bus yang akan ditambahkan.',
            style: TextStyle(
              color: Color(0xFF8794A5),
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 23),

          _buildInputField(
            'Nomor / Nama Bus',
            _busNameController,
            'Contoh: BUS 3 (BA123)',
            icon: Icons.directions_bus_outlined,
          ),

          const SizedBox(height: 17),

          // ASAL DAN TUJUAN
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildInputField(
                  'Kota Asal',
                  _fromController,
                  'Jakarta',
                  icon: Icons.trip_origin_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  'Kota Tujuan',
                  _toController,
                  'Bandung',
                  icon: Icons.location_on_outlined,
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          // WAKTU
          GestureDetector(
            onTap: _selectTime,
            child: AbsorbPointer(
              child: _buildInputField(
                'Waktu Keberangkatan',
                _timeController,
                'Pilih waktu',
                icon: Icons.access_time_rounded,
                readOnly: true,
              ),
            ),
          ),

          const SizedBox(height: 17),

          // HARGA
          _buildInputField(
            'Harga Tiket per Kursi',
            _priceController,
            'Contoh: 150000',
            icon: Icons.payments_outlined,
            keyboardType: TextInputType.number,
          ),

          const SizedBox(height: 17),

          // FASILITAS
          _buildInputField(
            'Deskripsi Fasilitas',
            _descriptionController,
            'Contoh: AC, Reclining Seat, USB Charger',
            icon: Icons.event_seat_outlined,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  // INPUT FIELD
  Widget _buildInputField(
    String label,
    TextEditingController controller,
    String hint, {
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: blue,
              ),
              const SizedBox(width: 7),
            ],
            Text(
              label,
              style: const TextStyle(
                color: navy,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        TextField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(
            fontSize: 13,
            color: navy,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFFADB8C5),
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            fillColor: const Color(0xFFF7F9FC),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            suffixIcon: readOnly
                ? const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: blue,
                  )
                : null,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE7EDF4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: blue,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // TOMBOL SIMPAN
  Widget _buildSaveButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      child: SizedBox(
        width: double.infinity,
        height: 53,
        child: ElevatedButton(
          onPressed: _isSaving ? null : _saveBus,
          style: ElevatedButton.styleFrom(
            backgroundColor: navy,
            disabledBackgroundColor: Colors.grey.shade400,
            elevation: 2,
            shadowColor: navy.withOpacity(0.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.save_outlined,
                      color: Colors.white,
                      size: 19,
                    ),
                    const SizedBox(width: 9),
                    Text(
                      _isEditing
                          ? 'Simpan Perubahan'
                          : 'Simpan Bus & Buat Kursi',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
