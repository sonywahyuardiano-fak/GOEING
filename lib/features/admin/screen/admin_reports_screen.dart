
import 'package:flutter/material.dart';
import '../../../models/report_model.dart';
import '../../../services/supabase_service.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  static const Color navy = Color(0xFF18365B);
  static const Color blue = Color(0xFF4386B5);
  static const Color orange = Color(0xFFF28A32);
  static const Color background = Color(0xFFF4F7FB);

  int _selectedPeriodIndex = 2;

  DateTime _startDate = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );

  DateTime _endDate = DateTime(
    DateTime.now().year,
    DateTime.now().month + 1,
    0,
  );

  Future<dynamic>? _revenueFuture;

  @override
  void initState() {
    super.initState();
    _calculateRevenue();
  }

  void _calculateRevenue() {
    setState(() {
      _revenueFuture =
          SupabaseService.instance.calculateTotalRevenue(
        startDate: _startDate,
        endDate: _endDate,
      );
    });
  }

  void _updatePeriodDates(int index) {
    final now = DateTime.now();

    setState(() {
      _selectedPeriodIndex = index;

      if (index == 0) {
        _startDate = DateTime(now.year, now.month, now.day);
        _endDate = DateTime(now.year, now.month, now.day);
      } else if (index == 1) {
        _startDate = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 6));

        _endDate = DateTime(now.year, now.month, now.day);
      } else {
        _startDate = DateTime(now.year, now.month, 1);
        _endDate = DateTime(now.year, now.month + 1, 0);
      }

      _revenueFuture =
          SupabaseService.instance.calculateTotalRevenue(
        startDate: _startDate,
        endDate: _endDate,
      );
    });
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Pilih Tanggal Mulai',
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
        _startDate = picked;

        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }

        _selectedPeriodIndex = -1;
      });

      _calculateRevenue();
    }
  }

  Future<void> _selectEndDate() async {
    final today = DateTime.now();

    final initialDate = _endDate.isAfter(today)
        ? today
        : _endDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: _startDate,
      lastDate: today,
      helpText: 'Pilih Tanggal Akhir',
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
        _endDate = picked;
        _selectedPeriodIndex = -1;
      });

      _calculateRevenue();
    }
  }

  Future<void> _saveReport() async {
    final startStr = _formatDateForDatabase(_startDate);
    final endStr = _formatDateForDatabase(_endDate);

    try {
      await SupabaseService.instance.createReport(
        periodeAwal: startStr,
        periodeAkhir: endStr,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan berhasil disimpan'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan laporan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatDateForDatabase(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }

  String _formatRupiah(dynamic value) {
    final amount = (value as num?)?.toDouble() ?? 0;
    final formatted = amount.toStringAsFixed(0);
    final result = StringBuffer();

    for (int i = 0; i < formatted.length; i++) {
      result.write(formatted[i]);

      final remaining = formatted.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        result.write('.');
      }
    }

    return 'Rp ${result.toString()}';
  }

  Widget _buildHeader() {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back,
              color: navy,
              size: 25,
            ),
          ),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reports & Keuangan',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Laporan pendapatan GOEING',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.blueGrey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodButton(String title, int index) {
    final isSelected = _selectedPeriodIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => _updatePeriodDates(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: isSelected ? navy : background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.blueGrey,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateBox({
    required String title,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFE0E7ED),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: blue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(date),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: navy,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.calendar_month,
                color: orange,
                size: 20,
              ),
              SizedBox(width: 10),
              Text(
                'Periode Laporan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _buildPeriodButton('Hari Ini', 0),
              const SizedBox(width: 8),
              _buildPeriodButton('7 Hari', 1),
              const SizedBox(width: 8),
              _buildPeriodButton('Bulan Ini', 2),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Pilih Rentang Tanggal',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: navy,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildDateBox(
                title: 'Tanggal Mulai',
                date: _startDate,
                onTap: _selectStartDate,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Icon(
                  Icons.arrow_forward,
                  color: blue,
                ),
              ),
              _buildDateBox(
                title: 'Tanggal Akhir',
                date: _endDate,
                onTap: _selectEndDate,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Ketuk tanggal untuk mengubah periode laporan.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.blueGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF18365B),
            Color(0xFF4386B5),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: FutureBuilder<dynamic>(
        future: _revenueFuture,
        builder: (context, snapshot) {
          final revenue = snapshot.data;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Colors.white70,
                    size: 21,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'TOTAL PENDAPATAN',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              if (snapshot.connectionState == ConnectionState.waiting)
                const SizedBox(
                  height: 35,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                )
              else if (snapshot.hasError)
                const Text(
                  'Gagal memuat pendapatan',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                )
              else
                Text(
                  _formatRupiah(revenue),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_formatDate(_startDate)} - ${_formatDate(_endDate)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: _saveReport,
        icon: const Icon(
          Icons.save_alt,
          color: Colors.white,
        ),
        label: const Text(
          'Simpan Laporan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: navy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildReportHistory() {
    return StreamBuilder<List<ReportModel>>(
      stream: SupabaseService.instance.streamReports(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return const Text(
            'Gagal memuat riwayat laporan.',
            style: TextStyle(color: Colors.red),
          );
        }

        final reports = snapshot.data ?? [];

        if (reports.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Text(
              'Belum ada laporan yang disimpan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 13,
              ),
            ),
          );
        }

        return Column(
          children: reports.map((report) {
            final start = DateTime.tryParse(report.periodeAwal);
            final end = DateTime.tryParse(report.periodeAkhir);

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.description_outlined,
                      color: blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          start != null && end != null
                              ? '${_formatDate(start)} - ${_formatDate(end)}'
                              : '${report.periodeAwal} - ${report.periodeAkhir}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: navy,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          report.tanggalCetak != null
                              ? 'Dicetak: ${_formatDate(report.tanggalCetak!)}'
                              : 'Tanggal cetak tidak tersedia',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.blueGrey,
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              const SizedBox(height: 35),

              // Judul bagian diperbarui agar tidak mengulang
              // kata "Keuangan" pada judul halaman.
              const Text(
                'Ringkasan Pendapatan',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pantau pendapatan dari transaksi tiket bus.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.blueGrey,
                ),
              ),

              const SizedBox(height: 24),

              _buildPeriodCard(),

              const SizedBox(height: 22),

              _buildRevenueCard(),

              const SizedBox(height: 20),

              _buildSaveButton(),

              const SizedBox(height: 30),

              const Text(
                'Riwayat Laporan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),

              const SizedBox(height: 14),

              _buildReportHistory(),
            ],
          ),
        ),
      ),
    );
  }
}
