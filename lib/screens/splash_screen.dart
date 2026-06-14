import 'package:flutter/material.dart';
import 'main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );

    _scaleAnim = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
      ),
    );

    _glowAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
    );

    _controller.forward();

    // Navigate setelah animasi selesai + sedikit delay
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const MainScreen(),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                // Glow background blur
                FadeTransition(
                  opacity: _glowAnim,
                  child: Container(
                    width: 380,
                    height: 380,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF6B7FE8).withValues(alpha: 0.25),
                          const Color(0xFF9BB5F8).withValues(alpha: 0.12),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),

                // Logo
                // Logo Kawan Tuli
                FadeTransition(
                  opacity: _fadeAnim,
                  child: ScaleTransition(
                    scale: _scaleAnim,
                    child: Container(
                      width: 220, // Sesuaikan ukuran lebarnya
                      height: 220, // Sesuaikan ukuran tingginya
                      child: Image.asset(
                        'assets/images/Logo Unspoken.png', // Sesuaikan dengan nama file gambar Anda
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Custom painter untuk logo U+cangkir Unspoken Coffee
class _UnspokenLogoIcon extends StatelessWidget {
  final double size;
  const _UnspokenLogoIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _LogoPainter(),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Huruf U - dua batang vertikal + lengkung bawah
    final path = Path();
    // Batang kiri U
    path.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.05, w * 0.28, h * 0.55),
      const Radius.circular(4),
    ));
    // Batang kanan U
    path.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.60, h * 0.05, w * 0.28, h * 0.55),
      const Radius.circular(4),
    ));
    // Lengkung bawah U (semicircle)
    final rect = Rect.fromLTWH(w * 0.12, h * 0.30, w * 0.76, h * 0.50);
    path.addOval(rect);

    canvas.drawPath(path, paint);

    // Garis tengah (bagian cangkir / pemisah)
    final linePaint = Paint()
      ..color = const Color(0xFF3D52D5)
      ..strokeWidth = w * 0.07
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.50, h * 0.38),
      Offset(w * 0.50, h * 0.72),
      linePaint,
    );

    // Titik/bulatan di bawah garis (seperti logo asli)
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.78),
      w * 0.055,
      Paint()..color = const Color(0xFF3D52D5),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
