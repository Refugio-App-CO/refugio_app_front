import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/escaneo_controller.dart';
import '../theme/app_dimens.dart';

class EscaneoScreen extends ConsumerStatefulWidget {
  const EscaneoScreen({super.key});

  @override
  ConsumerState<EscaneoScreen> createState() => _EscaneoScreenState();
}

class _EscaneoScreenState extends ConsumerState<EscaneoScreen> {
  bool _navegando = false;

  void _revisarCompletado(EscaneoState estado) {
    if (estado.completo && !_navegando) {
      _navegando = true;
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) context.pushReplacement('/escaneo/listo');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(escaneoControllerProvider);
    _revisarCompletado(estado);
    final p = estado.progreso;
    final instruccion = p < 40 ? 'Camina lentamente alrededor' : (p < 80 ? 'Apunta ahora al techo' : 'Casi listo, cierra el recorrido');

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F10),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  _BotonCirculo(icon: Icons.close_rounded, onTap: () => context.pop()),
                  const Spacer(),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: const Color(0x8C000000), borderRadius: AppRadius.rXl),
                    child: const Text('Sala del apartamento', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 13.5, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                  const Spacer(),
                  _BotonCirculo(icon: Icons.flash_on_rounded, onTap: () {}),
                ],
              ),
            ),
            Positioned(
              top: 188,
              left: 44,
              right: 44,
              height: 290,
              child: const _Reticula(),
            ),
            Positioned(
              top: 506,
              left: AppSpace.screenH,
              right: AppSpace.screenH,
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                decoration: BoxDecoration(
                  color: const Color(0xD90A0F10),
                  borderRadius: AppRadius.rLg,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(instruccion, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 17, height: 1.3, fontWeight: FontWeight.w600, color: Colors.white))),
                        Text('$p%', style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF7ED6E6))),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Apunta a las esquinas y a los muebles grandes.', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 14, height: 1.45, color: Colors.white.withValues(alpha: 0.72))),
                    const SizedBox(height: AppSpace.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        height: 8,
                        child: Stack(
                          children: [
                            Container(color: Colors.white.withValues(alpha: 0.14)),
                            AnimatedFractionallySizedBox(
                              duration: const Duration(milliseconds: 300),
                              widthFactor: p / 100,
                              child: Container(color: const Color(0xFF7ED6E6)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Wrap(
                      spacing: 8,
                      children: [
                        if (p < 18) _ChipDeteccion('Buscando…', detectado: false),
                        if (p >= 18) _ChipDeteccion('Sofá ✓', detectado: true),
                        if (p >= 46) _ChipDeteccion('Mesa ✓', detectado: true),
                        if (p >= 78) _ChipDeteccion('Pared norte', detectado: true),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 34,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _BotonPill(label: estado.pausado ? 'Reanudar' : 'Pausar', onTap: () => ref.read(escaneoControllerProvider.notifier).alternarPausa()),
                  const SizedBox(width: 22),
                  GestureDetector(
                    onTap: () => ref.read(escaneoControllerProvider.notifier).terminarAhora(),
                    child: Container(
                      width: 76,
                      height: 76,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 4)),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(color: const Color(0xFFFF8A80), borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 22),
                  _BotonPill(label: 'Ayuda', onTap: null),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Reticula extends StatefulWidget {
  const _Reticula();
  @override
  State<_Reticula> createState() => _ReticulaState();
}

class _ReticulaState extends State<_Reticula> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2100))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: AppRadius.rXl, border: Border.all(color: const Color(0x8C7ED6E6), width: 2)),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Align(
          alignment: Alignment(0, -1 + 2 * _c.value),
          child: Container(height: 2, color: const Color(0xFF7ED6E6)),
        ),
      ),
    );
  }
}

class _ChipDeteccion extends StatelessWidget {
  const _ChipDeteccion(this.label, {required this.detectado});
  final String label;
  final bool detectado;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: detectado ? const Color(0x297ED6E6) : Colors.white.withValues(alpha: 0.10),
        borderRadius: AppRadius.rXl,
      ),
      child: Text(label, style: TextStyle(fontFamily: 'SourceSans3', fontSize: 12.5, fontWeight: FontWeight.w600, color: detectado ? const Color(0xFF7ED6E6) : Colors.white70)),
    );
  }
}

class _BotonCirculo extends StatelessWidget {
  const _BotonCirculo({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x80000000),
      shape: const CircleBorder(),
      child: InkWell(customBorder: const CircleBorder(), onTap: onTap, child: SizedBox(width: 48, height: 48, child: Icon(icon, color: Colors.white))),
    );
  }
}

class _BotonPill extends StatelessWidget {
  const _BotonPill({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: onTap == null ? 0.06 : 0.14),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(fontFamily: 'SourceSans3', fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: onTap == null ? 0.4 : 1))),
        ),
      ),
    );
  }
}
