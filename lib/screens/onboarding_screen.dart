import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_dimens.dart';
import '../widgets/common.dart';

class Onboarding1Screen extends StatelessWidget {
  const Onboarding1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return _OnboardingScaffold(
      pasoActivo: 0,
      ilustracion: const _IlustracionPaso1(),
      eyebrow: 'Cómo funciona',
      titulo: 'Junto a lo sólido, no debajo de lo que cae',
      parrafo:
          'Escaneas el cuarto con la cámara y Refugio marca el espacio junto a los '
          'muebles macizos: el triángulo de la vida.',
      onContinuar: () => context.go('/onboarding/2'),
    );
  }
}

class Onboarding2Screen extends StatelessWidget {
  const Onboarding2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return _OnboardingScaffold(
      pasoActivo: 1,
      ilustracion: const _IlustracionPaso2(),
      eyebrow: 'Paso 2',
      titulo: 'Caminas alrededor del cuarto una vez',
      parrafo: 'Apunta a las esquinas y a los muebles grandes. Toma unos 40 segundos.',
      nota: 'Las imágenes se procesan en tu teléfono.',
      onContinuar: () => context.go('/onboarding/3'),
    );
  }
}

class _OnboardingScaffold extends StatelessWidget {
  const _OnboardingScaffold({
    required this.pasoActivo,
    required this.ilustracion,
    required this.eyebrow,
    required this.titulo,
    required this.parrafo,
    required this.onContinuar,
    this.nota,
  });

  final int pasoActivo;
  final Widget ilustracion;
  final String eyebrow;
  final String titulo;
  final String parrafo;
  final String? nota;
  final VoidCallback onContinuar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9F9),
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpace.screenH),
                child: SizedBox(
                  height: 48,
                  child: TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Omitir', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF14606E))),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.screenH),
              child: ClipRRect(borderRadius: AppRadius.rXl, child: SizedBox(height: 300, width: double.infinity, child: ilustracion)),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppSpace.screenH, 30, AppSpace.screenH, AppSpace.screenH),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow(eyebrow),
                    const SizedBox(height: 10),
                    Text(titulo, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 30, height: 1.15, fontWeight: FontWeight.w700, color: Color(0xFF101A1C))),
                    const SizedBox(height: 14),
                    Text(parrafo, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 16, height: 1.55, color: Color(0xFF404C4E))),
                    if (nota != null) ...[
                      const SizedBox(height: AppSpace.md),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: 14),
                        decoration: BoxDecoration(color: const Color(0xFFEDF2F3), borderRadius: BorderRadius.circular(14)),
                        child: Text(nota!, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 14, height: 1.4, color: Color(0xFF404C4E))),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.screenH, 0, AppSpace.screenH, 34),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(2, (i) {
                      final activo = i == pasoActivo;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: AnimatedContainer(
                          duration: AppMotion.base,
                          width: activo ? 22 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: activo ? const Color(0xFF14606E) : const Color(0xFFC4CFD0),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpace.md),
                  SizedBox(
                    height: 56,
                    child: FilledButton(onPressed: onContinuar, child: const Text('Continuar')),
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

class _IlustracionPaso1 extends StatelessWidget {
  const _IlustracionPaso1();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE4EDEE),
      child: CustomPaint(
        painter: _RayasPrimaryPainter(),
        child: Stack(
          children: [
            Positioned(
              left: 56,
              top: 60,
              child: Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFFD400).withValues(alpha: 0.28),
                  border: Border.all(color: const Color(0xFFC79E00), width: 3),
                ),
                child: const Text('1', style: TextStyle(fontFamily: 'Archivo', fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF5A4800))),
              ),
            ),
            Positioned(
              right: 70,
              bottom: 66,
              child: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF14606E), width: 2, style: BorderStyle.solid),
                ),
                child: const Text('2', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF14606E))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RayasPrimaryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF14606E).withValues(alpha: 0.10)
      ..strokeWidth = 2;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(45 * 3.14159265 / 180);
    final diag = size.width + size.height;
    for (double x = -diag; x < diag; x += 14) {
      canvas.drawLine(Offset(x, -diag), Offset(x, diag), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _IlustracionPaso2 extends StatefulWidget {
  const _IlustracionPaso2();

  @override
  State<_IlustracionPaso2> createState() => _IlustracionPaso2State();
}

class _IlustracionPaso2State extends State<_IlustracionPaso2> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2100))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF101A1C),
      alignment: Alignment.center,
      child: Container(
        width: 150,
        height: 150,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF7ED6E6).withValues(alpha: 0.70), width: 2),
        ),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            return Align(
              alignment: Alignment(0, -1 + 2 * _c.value),
              child: Container(
                width: 190,
                height: 2,
                decoration: BoxDecoration(
                  color: const Color(0xFF7ED6E6),
                  boxShadow: [BoxShadow(color: const Color(0xFF7ED6E6).withValues(alpha: 0.6), blurRadius: 18, spreadRadius: 3)],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
