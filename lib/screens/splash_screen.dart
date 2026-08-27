import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/common.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1900), _continuar);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _continuar() {
    _timer?.cancel();
    if (mounted) context.go('/onboarding/1');
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _continuar,
      child: Scaffold(
        backgroundColor: const Color(0xFF0D1416),
        body: CustomPaint(
          painter: _RayasPainter(),
          child: SizedBox.expand(
            child: Column(
              children: [
                const Spacer(flex: 5),
                _EntraCascada(
                  delay: const Duration(milliseconds: 0),
                  child: Container(
                    width: 104,
                    height: 104,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(BorderSide(color: Color(0xFF7ED6E6), width: 3)),
                    ),
                    child: CustomPaint(size: const Size(52, 44), painter: _TrianguloPainter()),
                  ),
                ),
                const SizedBox(height: 28),
                _EntraCascada(
                  delay: const Duration(milliseconds: 100),
                  child: const Text(
                    'Refugio',
                    style: TextStyle(fontFamily: 'SourceSans3', fontSize: 34, height: 1.1, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 8),
                _EntraCascada(
                  delay: const Duration(milliseconds: 200),
                  child: const Text(
                    'Tu lugar seguro, antes del sismo',
                    style: TextStyle(fontFamily: 'SourceSans3', fontSize: 15, height: 1.4, color: Color(0xFFBEC8C9)),
                  ),
                ),
                const Spacer(flex: 6),
                const Padding(
                  padding: EdgeInsets.only(bottom: 56),
                  child: TextoLatiendo(
                    'Cargando tus lugares…',
                    style: TextStyle(fontFamily: 'SourceSans3', fontSize: 12, color: Color(0xFF6D7A7C)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EntraCascada extends StatefulWidget {
  const _EntraCascada({required this.child, required this.delay});
  final Widget child;
  final Duration delay;

  @override
  State<_EntraCascada> createState() => _EntraCascadaState();
}

class _EntraCascadaState extends State<_EntraCascada> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.02),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class _TrianguloPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFD400));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Textura de rayas diagonales a 115°, blanco 3.5%, 2 px cada 12 px.
class _RayasPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 2;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(115 * 3.14159265 / 180);
    final diag = (size.width + size.height);
    for (double x = -diag; x < diag; x += 12) {
      canvas.drawLine(Offset(x, -diag), Offset(x, diag), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
