import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:product_list/bloc/splash_screen_bloc.dart';
import 'package:product_list/ui/screens/product_list_screen.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider(
      create: (context) => SplashScreenBloc(),
      dispose: (context, bloc) => bloc.dispose(),
      child: const _SplashView(),
    );
  }
}

class _SplashView extends StatefulWidget {
  const _SplashView();

  @override
  State<_SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<_SplashView>
    with SingleTickerProviderStateMixin {
  // Palette lifted straight from the design.
  static const Color _coral = Color(0xFFEC5E3D);
  static const Color _cream = Color(0xFFFBF6F0);
  static const Color _shadow = Color.fromRGBO(155, 45, 25, 0.35);

  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    // The loading ring rotates once every 0.8s, matching the CSS `wm-spin`.
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();

    _bootstrap();
  }

  /// Runs startup work, then hands off to the product catalog once it settles.
  Future<void> _bootstrap() async {
    await context.read<SplashScreenBloc>().getBuildFlavor();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ProductListScreen()),
    );
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _coral,
      body: Stack(
        children: [
          // Decorative translucent circles bleeding off the corners.
          Positioned(
            top: -90,
            right: -70,
            child: _softCircle(260, Colors.white.withValues(alpha: 0.08)),
          ),
          Positioned(
            bottom: -110,
            left: -80,
            child: _softCircle(300, Colors.white.withValues(alpha: 0.07)),
          ),

          // Brand lockup, centered.
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: _cream,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [
                      BoxShadow(
                        color: _shadow,
                        offset: Offset(0, 18),
                        blurRadius: 40,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    size: 46,
                    color: _coral,
                  ),
                ),
                const SizedBox(height: 26),
                Text(
                  'Warm Market',
                  style: GoogleFonts.bricolageGrotesque(
                    fontWeight: FontWeight.w700,
                    fontSize: 34,
                    height: 1,
                    letterSpacing: -0.4,
                    color: _cream,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Everyday finds, gently curated',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    letterSpacing: 0.3,
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
              ],
            ),
          ),

          // Loading indicator pinned near the bottom.
          Positioned(
            left: 0,
            right: 0,
            bottom: 70,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RotationTransition(
                  turns: _spinController,
                  child: CustomPaint(
                    size: const Size.square(26),
                    painter: _SpinnerPainter(
                      trackColor: Colors.white.withValues(alpha: 0.32),
                      indicatorColor: _cream,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Loading your store…',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _softCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Draws a full translucent ring with a solid arc at the top, reproducing the
/// CSS spinner (a circular border whose top edge is highlighted).
class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter({
    required this.trackColor,
    required this.indicatorColor,
  });

  final Color trackColor;
  final Color indicatorColor;

  static const double _stroke = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - _stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    // ~90° highlighted arc centered on the top of the ring.
    final indicator = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..color = indicatorColor;
    canvas.drawArc(
      rect,
      -math.pi / 2 - math.pi / 4,
      math.pi / 2,
      false,
      indicator,
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) =>
      oldDelegate.trackColor != trackColor ||
      oldDelegate.indicatorColor != indicatorColor;
}
