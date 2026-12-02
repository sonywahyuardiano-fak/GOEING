
import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import 'admin_bus_list_screen.dart';
import 'admin_add_edit_bus_screen.dart';
import 'admin_account_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_refund_approval_screen.dart';
import '../../../services/supabase_service.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _currentIndex = 0;

  static const Color navy = Color(0xFF183B63);
  static const Color blue = Color(0xFF518DB5);
  static const Color orange = Color(0xFFF28A32);
  static const Color background = Color(0xFFF4F7FA);

  void _openPage(String routeName, Widget page) {
    Navigator.push(
      context,
      AppPageRoute(name: routeName, builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminUser = SupabaseService.instance.currentUser;
    final adminName = adminUser?.namaLengkap.isNotEmpty == true
        ? adminUser!.namaLengkap
        : 'Admin';

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1250),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopBar(),

                    const SizedBox(height: 28),

                    Text(
                      'Halo, $adminName! 👋',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: navy,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Ada perubahan apa hari ini?',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF84909D),
                      ),
                    ),

                    const SizedBox(height: 22),

                    _buildHeroBanner(),

                    const SizedBox(height: 28),

                    const Text(
                      'Menu Pengelolaan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: navy,
                      ),
                    ),

                    const SizedBox(height: 15),

                    _buildMenuCard(
                      icon: Icons.directions_bus_rounded,
                      title: 'Tambah Bus',
                      subtitle: 'Tambahkan armada dan informasi bus baru',
                      accent: blue,
                      onTap: () => _openPage(
                        AppRoutes.adminAddEditBus,
                        const AdminAddEditBusScreen(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    _buildMenuCard(
                      icon: Icons.receipt_long_rounded,
                      title: 'Persetujuan Refund',
                      subtitle: 'Periksa dan kelola pengajuan refund',
                      accent: orange,
                      onTap: () => _openPage(
                        AppRoutes.adminRefundApproval,
                        const AdminRefundApprovalScreen(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    _buildMenuCard(
                      icon: Icons.bar_chart_rounded,
                      title: 'Lihat Laporan',
                      subtitle: 'Pantau laporan dan ringkasan keuangan',
                      accent: const Color(0xFF6479AF),
                      onTap: () => _openPage(
                        AppRoutes.adminReports,
                        const AdminReportsScreen(),
                      ),
                    ),

                    const SizedBox(height: 22),

                    _buildFooterNote(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Image.asset(
          'assets/images/logo.png',
          height: 38,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Text(
            'GOEING',
            style: TextStyle(
              color: navy,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Spacer(),
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: navy,
            size: 23,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      height: 165,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF183B63),
            Color(0xFF397FAE),
          ],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      'PANEL ADMIN',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Kelola perjalanan\njadi lebih mudah.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),

                  const SizedBox(height: 7),

                  const Text(
                    'Semua kebutuhan armada dalam satu tempat.',
                    style: TextStyle(
                      color: Color(0xFFE1ECF5),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Image.asset(
                'assets/images/istockphoto-1268299100-612x612_1-removebg-preview 1.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.directions_bus_rounded,
                  size: 85,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: const Color(0xFFE9EEF3),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.11),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: accent,
                  size: 23,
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
                        color: navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF8995A2),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF9BA8B5),
                size: 23,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooterNote() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2F8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: blue,
            size: 18,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pastikan data armada dan transaksi selalu diperiksa secara berkala.',
              style: TextStyle(
                color: navy,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        if (index == 0) {
          setState(() => _currentIndex = 0);
        } else if (index == 1) {
          setState(() => _currentIndex = 1);
          _openPage(
            AppRoutes.adminBusList,
            const AdminBusListScreen(),
          );
        } else if (index == 2) {
          setState(() => _currentIndex = 2);
          _openPage(
            AppRoutes.adminAccount,
            const AdminAccountScreen(),
          );
        }
      },
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: blue,
      unselectedItemColor: const Color(0xFF9AA6B2),
      selectedLabelStyle: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: 11,
      ),
      showSelectedLabels: true,
      showUnselectedLabels: true,
      elevation: 0,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: 'Beranda',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.directions_bus_rounded),
          label: 'Bus',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Akun',
        ),
      ],
    );
  }
}
