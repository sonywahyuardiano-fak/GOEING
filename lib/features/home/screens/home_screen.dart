import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import '../../home/screens/search_result_screen.dart';
import '../../home/screens/history_screen.dart';
import '../../home/screens/account_screen.dart';
import 'customer_service_screen.dart';
import '../../../services/supabase_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  late Future<List<String>> _locationsFuture;

  int _selectedPassengers = 2;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 6, minute: 30);

  @override
  void initState() {
    super.initState();
    _locationsFuture = SupabaseService.instance.getBusLocations();
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  void _reloadLocations() {
    setState(() {
      _locationsFuture = SupabaseService.instance.getBusLocations();
    });
  }

  void _showPassengerPicker() {
    showDialog(
      context: context,
      builder: (context) {
        int tempPassengers = _selectedPassengers;
        return AlertDialog(
          title: const Text('Pilih Jumlah Penumpang'),
          content: StatefulBuilder(
            builder: (context, setStateDialog) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: tempPassengers > 1
                        ? () => setStateDialog(() => tempPassengers--)
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      '$tempPassengers orang',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: tempPassengers < 10
                        ? () => setStateDialog(() => tempPassengers++)
                        : null,
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  navigateBack(context, fallbackRoute: AppRoutes.home),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _selectedPassengers = tempPassengers;
                });
                Navigator.pop(context);
              },
              child: const Text('Pilih'),
            ),
          ],
        );
      },
    );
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

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = SupabaseService.instance.currentUser;
    final userName = user?.namaLengkap.isNotEmpty == true
        ? user!.namaLengkap
        : 'Penumpang';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Row(
                  children: [
                    const SizedBox(width: 48),
                    Expanded(
                      child: Center(
                        child: Image.asset(
                          'assets/images/logo.png',
                          height: 35,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Customer Service',
                      onPressed: () {
                        Navigator.push(
                          context,
                          AppPageRoute(
                            name: AppRoutes.customerService,
                            builder: (context) => const CustomerServiceScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.support_agent,
                        color: Color(0xFF3B6291),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),

              Text.rich(
                TextSpan(
                  style: const TextStyle(
                    color: Color(0xFF1F3553),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                  children: [
                    const TextSpan(text: 'Halo, '),
                    TextSpan(
                      text: userName,
                      style: const TextStyle(color: Color(0xFF5188B1)),
                    ),
                    const TextSpan(text: '.\n'),
                    const TextSpan(
                      text: 'Sedang mencari bis?',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),

              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/istockphoto-1268299100-612x612_1-removebg-preview 1.png',
                  width: double.infinity,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 150,
                    color: Colors.blue.shade50,
                    child: const Center(
                      child: Icon(
                        Icons.directions_bus,
                        size: 50,
                        color: Color(0xFF3B6291),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Form Pencarian Bus
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFC),
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(color: Colors.black12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildLocationFields(),
                    const Divider(height: 20, thickness: 0.5),

                    InkWell(
                      onTap: _showPassengerPicker,
                      child: _buildInfoRow(
                        icon: Icons.group_outlined,
                        iconColor: Colors.black54,
                        label: 'Penumpang',
                        value: '$_selectedPassengers orang',
                      ),
                    ),
                    const Divider(height: 20, thickness: 0.5),

                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: _selectDate,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                  color: Colors.black54,
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Tanggal',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.black54,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          height: 30,
                          width: 1,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: _selectTime,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 18,
                                  color: Colors.black54,
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Pukul',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.black54,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Tombol Cari
              Center(
                child: SizedBox(
                  width: 200,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_fromController.text.isEmpty ||
                          _toController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Pilih kota asal dan tujuan terlebih dahulu.',
                            ),
                          ),
                        );
                        return;
                      }
                      final formattedDate =
                          '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
                      Navigator.push(
                        context,
                        AppPageRoute(
                          name: AppRoutes.searchResults,
                          arguments: {
                            'initialFrom': _fromController.text.trim(),
                            'initialTo': _toController.text.trim(),
                            'initialDate': formattedDate,
                            'passengers': _selectedPassengers,
                          },
                          builder: (context) => SearchResultScreen(
                            initialFrom: _fromController.text.trim(),
                            initialTo: _toController.text.trim(),
                            initialDate: formattedDate,
                            passengers: _selectedPassengers,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5188B1),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Cari',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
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
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: const Color(0xFF3B6291),
          unselectedItemColor: Colors.black,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          backgroundColor: Colors.white,
          elevation: 0,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
            if (index == 1) {
              Navigator.push(
                context,
                AppPageRoute(
                  name: AppRoutes.history,
                  builder: (context) => const HistoryScreen(),
                ),
              );
            } else if (index == 2) {
              Navigator.push(
                context,
                AppPageRoute(
                  name: AppRoutes.account,
                  builder: (context) => const AccountScreen(),
                ),
              );
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.search, size: 28),
              label: 'Search',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.article_outlined, size: 28),
              label: 'History',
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

  Widget _buildLocationFields() {
    return FutureBuilder<List<String>>(
      future: _locationsFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gagal memuat kota dari Supabase: ${snapshot.error}',
                style: TextStyle(color: Colors.red.shade700, fontSize: 12),
              ),
              TextButton.icon(
                onPressed: _reloadLocations,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Column(
            children: [
              _buildLocationDropdownRow(
                icon: Icons.location_on,
                label: 'Dari',
                hintText: 'Memuat kota...',
                locations: const [],
                controller: _fromController,
              ),
              const Divider(height: 20, thickness: 0.5),
              _buildLocationDropdownRow(
                icon: Icons.adjust,
                label: 'Ke',
                hintText: 'Memuat kota...',
                locations: const [],
                controller: _toController,
              ),
            ],
          );
        }

        final locations = snapshot.data ?? const <String>[];
        if (locations.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Belum ada kota asal atau tujuan pada data bus.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          );
        }

        return Column(
          children: [
            _buildLocationDropdownRow(
              icon: Icons.location_on,
              label: 'Dari',
              hintText: 'Pilih kota asal',
              locations: locations,
              controller: _fromController,
            ),
            const Divider(height: 20, thickness: 0.5),
            _buildLocationDropdownRow(
              icon: Icons.adjust,
              label: 'Ke',
              hintText: 'Pilih kota tujuan',
              locations: locations,
              controller: _toController,
            ),
          ],
        );
      },
    );
  }

  Widget _buildLocationDropdownRow({
    required IconData icon,
    required String label,
    required String hintText,
    required List<String> locations,
    required TextEditingController controller,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 18, color: Colors.black),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 2),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: locations.contains(controller.text)
                      ? controller.text
                      : null,
                  isExpanded: true,
                  hint: Text(
                    hintText,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade400,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  items: locations
                      .map(
                        (location) => DropdownMenuItem<String>(
                          value: location,
                          child: Text(
                            location,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: locations.isEmpty
                      ? null
                      : (location) {
                          setState(() {
                            controller.text = location ?? '';
                          });
                        },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
