import 'package:flutter/material.dart';
import '../../../utils/app_routes.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const Color _navy = Color(0xFF183B63);
  static const Color _blue = Color(0xFF4F91BE);
  static const Color _orange = Color(0xFFFF8A32);
  static const Color _ink = Color(0xFF172B40);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 760;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 36 : 20,
            vertical: isWide ? 28 : 18,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(isWide ? 34 : 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: _navy.withOpacity(0.08),
                      blurRadius: 34,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: isWide
                    ? _buildWideLayout(context)
                    : _buildCompactLayout(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 11,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 18, 34, 18),
            child: _buildWelcomeCopy(context, centered: false),
          ),
        ),
        Expanded(flex: 12, child: _buildHeroImage(height: 430)),
      ],
    );
  }

  Widget _buildCompactLayout(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        _buildLogo(width: 190),
        const SizedBox(height: 24),
        _buildHeroImage(height: 210),
        const SizedBox(height: 30),
        _buildWelcomeCopy(context, centered: true),
      ],
    );
  }

  Widget _buildWelcomeCopy(BuildContext context, {required bool centered}) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    final titleSize = centered ? 27.0 : 36.0;
    final descriptionSize = centered ? 14.0 : 15.0;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 470),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: centered
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          if (!centered) ...[
            _buildLogo(width: 200),
            const SizedBox(height: 30),
            Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: _orange,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            const SizedBox(height: 22),
          ],

          Text(
            'Perjalanan nyaman,\nlebih mudah bersama GOEING.',
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: TextStyle(
              color: _ink,
              fontSize: titleSize,
              height: 1.22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'Pesan tiket bus secara online, pilih perjalananmu, '
            'dan nikmati pengalaman perjalanan yang praktis dan nyaman.',
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: TextStyle(
              color: const Color(0xFF718096),
              fontSize: descriptionSize,
              height: 1.7,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.1,
            ),
          ),

          const SizedBox(height: 28),

          if (centered)
            LayoutBuilder(
              builder: (context, constraints) {
                return Row(
                  children: [
                    Expanded(child: _buildLoginButton(context)),
                    const SizedBox(width: 14),
                    Expanded(child: _buildSignupButton(context)),
                  ],
                );
              },
            )
          else ...[
            SizedBox(width: 190, child: _buildLoginButton(context)),
            const SizedBox(height: 13),
            SizedBox(width: 190, child: _buildSignupButton(context)),
          ],

          const SizedBox(height: 20),

          Text(
            'BUSTICKETING WITH GOEING',
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: const TextStyle(
              color: Color(0xFF9AA8B7),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo({required double width}) {
    return Center(
      child: Image.asset(
        'assets/images/logo.png',
        width: width,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Text(
          'GOEING',
          style: TextStyle(
            color: _navy,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildHeroImage({required double height}) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/people-running-bus-background-with-bus-stop-hurry-symbols-isometric-illustration_1284-62222 1.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFFE7F1F8),
                  child: const Center(
                    child: Icon(
                      Icons.directions_bus_rounded,
                      size: 92,
                      color: _blue,
                    ),
                  ),
                );
              },
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 95,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, _navy.withOpacity(0.48)],
                  ),
                ),
              ),
            ),

            Positioned(
              left: 18,
              bottom: 18,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.94),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.route_rounded, color: _orange, size: 17),
                    SizedBox(width: 7),
                    Text(
                      'Mulai perjalananmu',
                      style: TextStyle(
                        color: _navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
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

  Widget _buildLoginButton(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            AppPageRoute(
              name: AppRoutes.login,
              builder: (context) => const LoginScreen(),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _navy,
          foregroundColor: Colors.white,
          elevation: 3,
          shadowColor: _navy.withOpacity(0.22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: const Text(
          'MASUK',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildSignupButton(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: () {
          Navigator.push(
            context,
            AppPageRoute(
              name: AppRoutes.signup,
              builder: (context) => const SignupScreen(),
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: _navy,
          side: const BorderSide(color: _blue, width: 1.5),
          backgroundColor: const Color(0xFFF7FBFE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: const Text(
          'DAFTAR',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }
}
