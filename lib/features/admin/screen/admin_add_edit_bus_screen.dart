import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import '../../admin/screen/admin_bus_detail.dart';
import '../../../models/bus_model.dart';
import '../../../services/supabase_service.dart';

class AdminAddEditBusScreen extends StatefulWidget {
  final BusModel? bus;

  const AdminAddEditBusScreen({super.key, this.bus});

  @override
  State<AdminAddEditBusScreen> createState() => _AdminAddEditBusScreenState();
}

class _AdminAddEditBusScreenState extends State<AdminAddEditBusScreen> {
  final TextEditingController _busNameController = TextEditingController();
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  bool _isSaving = false;

  bool get _isEditing => widget.bus != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final bus = widget.bus!;
      _busNameController.text = bus.nomorBus;
      _fromController.text = bus.asal;
      _toController.text = bus.tujuan;
      _dateController.text = bus.tanggal;
      _timeController.text = bus.waktu;
      _priceController.text = bus.hargaTiket.toStringAsFixed(0);
      _descriptionController.text = bus.deskripsiFasilitas ?? '';
    } else {
      final now = DateTime.now();
      _dateController.text =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      _timeController.text = '08:00';
      _priceController.text = '150000';
    }
  }

  @override
  void dispose() {
    _busNameController.dispose();
    _fromController.dispose();
    _toController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_dateController.text) ?? now,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _dateController.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _timeController.text =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _saveBus() async {
    final busName = _busNameController.text.trim();
    final asal = _fromController.text.trim();
    final tujuan = _toController.text.trim();
    final tanggal = _dateController.text.trim();
    final waktu = _timeController.text.trim();
    final priceStr = _priceController.text.trim().replaceAll(
      RegExp(r'[^\d.]'),
      '',
    );
    final price = double.tryParse(priceStr) ?? 0.0;
    final deskripsi = _descriptionController.text.trim();

    if (busName.isEmpty || asal.isEmpty || tujuan.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nomor Bus, Asal, dan Tujuan wajib diisi.'),
        ),
      );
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
          const SnackBar(content: Text('Armada bus berhasil diperbarui!')),
        );
        Navigator.pop(context);
      } else {
        final newBus = await SupabaseService.instance.addBus(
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
            content: Text('Bus ${newBus.nomorBus} berhasil ditambahkan!'),
          ),
        );
        Navigator.pushReplacement(
          context,
          AppPageRoute(
            name: AppRoutes.busDetail,
            arguments: busRouteData(newBus),
            builder: (context) => BusDetailScreen(bus: newBus),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan bus: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 12.0,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => navigateBack(
                        context,
                        fallbackRoute: AppRoutes.adminBusList,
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
                        child: Text(
                          _isEditing ? 'Edit Armada Bus' : 'Tambah Armada Bus',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3B6291),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                  ],
                ),
              ),

              // Gambar Bus
              Image.asset(
                'assets/images/byd-adl-enviro200ev-2-resized 1.png',
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 150,
                  color: Colors.grey.shade100,
                  child: const Center(
                    child: Icon(
                      Icons.directions_bus,
                      size: 50,
                      color: Color(0xFF5188B1),
                    ),
                  ),
                ),
              ),

              // Form Input
              Transform.translate(
                offset: const Offset(0, -20),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20.0),
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInputField(
                        'Nomor / Nama Bus',
                        _busNameController,
                        'Contoh: BUS 3 (BA123)',
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: _buildInputField(
                              'Kota Asal',
                              _fromController,
                              'Contoh: Jakarta',
                              icon: Icons.location_on,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInputField(
                              'Kota Tujuan',
                              _toController,
                              'Contoh: Bandung',
                              icon: Icons.location_on_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: _selectDate,
                              child: AbsorbPointer(
                                child: _buildInputField(
                                  'Tanggal',
                                  _dateController,
                                  'YYYY-MM-DD',
                                  icon: Icons.calendar_today_outlined,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: _selectTime,
                              child: AbsorbPointer(
                                child: _buildInputField(
                                  'Waktu',
                                  _timeController,
                                  'HH:MM',
                                  icon: Icons.access_time_rounded,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _buildInputField(
                        'Harga Tiket per Kursi',
                        _priceController,
                        'Contoh: 150000',
                        icon: Icons.payments_outlined,
                      ),
                      const SizedBox(height: 16),

                      _buildInputField(
                        'Deskripsi Fasilitas',
                        _descriptionController,
                        'Contoh: AC, Reclining Seat, Audio, USB Charger',
                      ),
                    ],
                  ),
                ),
              ),

              // Tombol Save
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 10.0,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveBus,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1F3553),
                      disabledBackgroundColor: Colors.grey.shade400,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: _isSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            _isEditing
                                ? 'Simpan Perubahan'
                                : 'Simpan Bus & Buat Kursi',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller,
    String hint, {
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: Colors.black87),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF5188B1)),
            ),
          ),
        ),
      ],
    );
  }
}
