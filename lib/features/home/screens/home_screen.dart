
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

  static const Color _navy = Color(0xFF1F3553);
  static const Color _blue = Color(0xFF5188B1);
  static const Color _orange = Color(0xFFF28A32);
  static const Color _background = Color(0xFFF4F7FB);
  static const Color _textSecondary = Color(0xFF718096);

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
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Pilih Jumlah Penumpang',
            style: TextStyle(
              color: _navy,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          content: StatefulBuilder(
            builder: (context, setStateDialog) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: _blue,
                      size: 30,
                    ),
                    onPressed: tempPassengers > 1
                        ? () => setStateDialog(() => tempPassengers--)
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '$tempPassengers orang',
                      style: const TextStyle(
                        fontSize: 17,
                        color: _navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: _blue,
                      size: 30,
                    ),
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
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Batal',
                style: TextStyle(color: _textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _selectedPassengers = tempPassengers;
                });
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _blue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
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
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _blue,
              onPrimary: Colors.white,
              onSurface: _navy,
            ),
          ),
          child: child!,
        );
      },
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
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _blue,
              onPrimary: Colors.white,
              onSurface: _navy,
            ),
          ),
          child: child!,
        );
      },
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
      backgroundColor: _background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 18,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HEADER
                    Row(
                      children: [
                        const Spacer(),
                        Image.asset(
                          'assets/images/logo.png',
                          height: 38,
                          fit: BoxFit.contain,
                        ),
                        const Spacer(),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFE5EAF0),
                            ),
                          ),
                          child: IconButton(
                            tooltip: 'Customer Service',
                            onPressed: () {
                              Navigator.push(
                                context,
                                AppPageRoute(
                                  name: AppRoutes.customerService,
                                  builder: (context) =>
                                      const CustomerServiceScreen(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.support_agent_rounded,
                              color: _navy,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // GREETING
                    Text(
                      'Halo, $userName!',
                      style: const TextStyle(
                        color: _navy,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Mau bepergian ke mana hari ini?',
                      style: TextStyle(
                        color: _textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // BANNER
                    Container(
                      width: double.infinity,
                      height: 155,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F0F8),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          Positioned(
                            right: -8,
                            top: 0,
                            bottom: 0,
                            child: Image.asset(
                              'assets/images/istockphoto-1268299100-612x612_1-removebg-preview 1.png',
                              width: 210,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const SizedBox(
                                  width: 190,
                                  child: Icon(
                                    Icons.directions_bus_rounded,
                                    size: 85,
                                    color: _blue,
                                  ),
                                );
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: SizedBox(
                              width: 190,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Perjalanan lebih mudah',
                                    style: TextStyle(
                                      color: _navy,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      height: 1.3,
                                    ),
                                  ),
                                  SizedBox(height: 7),
                                  Text(
                                    'Pesan tiket bus dengan praktis bersama GOEING.',
                                    style: TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 11,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // SEARCH FORM
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFE8EDF3),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _navy.withOpacity(0.05),
                            blurRadius: 16,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cari Perjalanan',
                            style: TextStyle(
                              color: _navy,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Tentukan tujuan dan jadwal perjalananmu.',
                            style: TextStyle(
                              color: _textSecondary,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(height: 20),

                          _buildLocationFields(),

                          const SizedBox(height: 14),
                          const Divider(
                            color: Color(0xFFE9EDF2),
                            height: 1,
                          ),
                          const SizedBox(height: 14),

                          // PASSENGERS
                          InkWell(
                            onTap: _showPassengerPicker,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 5,
                              ),
                              child: _buildInfoRow(
                                icon: Icons.people_outline_rounded,
                                iconColor: _blue,
                                label: 'Penumpang',
                                value: '$_selectedPassengers orang',
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),
                          const Divider(
                            color: Color(0xFFE9EDF2),
                            height: 1,
                          ),
                          const SizedBox(height: 16),

                          // DATE AND TIME
                          Row(
                            children: [
                              Expanded(
                                child: _buildDateTimeItem(
                                  icon: Icons.calendar_month_outlined,
                                  label: 'Tanggal',
                                  value:
                                      '${_selectedDate.day.toString().padLeft(2, '0')}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.year}',
                                  onTap: _selectDate,
                                ),
                              ),
                              Container(
                                height: 42,
                                width: 1,
                                color: const Color(0xFFE5EAF0),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildDateTimeItem(
                                  icon: Icons.access_time_rounded,
                                  label: 'Pukul',
                                  value:
                                      '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                                  onTap: _selectTime,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // SEARCH BUTTON
                          SizedBox(
                            width: double.infinity,
                            height: 49,
                            child: ElevatedButton.icon(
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

                                if (_fromController.text.trim() ==
                                    _toController.text.trim()) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Kota asal dan tujuan tidak boleh sama.',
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
                              icon: const Icon(
                                Icons.search_rounded,
                                size: 20,
                              ),
                              label: const Text(
                                'Cari Bus',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _blue,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(
              color: Color(0xFFE8EDF3),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: _blue,
          unselectedItemColor: const Color(0xFF94A3B8),
          showSelectedLabels: false,
          showUnselectedLabels: false,
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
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
              icon: Icon(Icons.search_rounded, size: 27),
              label: 'Search',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.article_outlined, size: 27),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded, size: 27),
              label: 'Account',
            ),
          ],
        ),
      ),
    );
  }

  // LOCATION FIELDS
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
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                ),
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
                icon: Icons.trip_origin_rounded,
                label: 'Dari',
                hintText: 'Memuat kota...',
                locations: const [],
                controller: _fromController,
              ),
              const Divider(
                color: Color(0xFFE9EDF2),
                height: 22,
              ),
              _buildLocationDropdownRow(
                icon: Icons.location_on_outlined,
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
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          );
        }

        return Column(
          children: [
            _buildLocationDropdownRow(
              icon: Icons.trip_origin_rounded,
              label: 'Dari',
              hintText: 'Pilih kota asal',
              locations: locations,
              controller: _fromController,
            ),
            const Divider(
              color: Color(0xFFE9EDF2),
              height: 22,
            ),
            _buildLocationDropdownRow(
              icon: Icons.location_on_outlined,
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

  // LOCATION DROPDOWN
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
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2F8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 19,
            color: _blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: locations.contains(controller.text)
                      ? controller.text
                      : null,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: _blue,
                  ),
                  hint: Text(
                    hintText,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF9AA6B2),
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _navy,
                  ),
                  items: locations.map((location) {
                    return DropdownMenuItem<String>(
                      value: location,
                      child: Text(
                        location,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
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

  // PASSENGER INFO
  Widget _buildInfoRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2F8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 19,
            color: iconColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _navy,
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: _blue,
        ),
      ],
    );
  }

  // DATE AND TIME ITEM
  Widget _buildDateTimeItem({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2F8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 18,
                color: _blue,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _navy,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
