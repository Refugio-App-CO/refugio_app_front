import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_dimens.dart';

class EscaneoListoScreen extends StatelessWidget {
  const EscaneoListoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F10),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 146,
              left: 44,
              right: 44,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: AppMotion.slow,
                curve: Curves.easeOutCubic,
                builder: (context, t, child) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, (1 - t) * 10), child: child)),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5FD98B).withValues(alpha: 0.10),
                    borderRadius: AppRadius.rXl,
                    border: Border.all(color: const Color(0xFF5FD98B), width: 3),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF5FD98B)),
                        child: const Icon(Icons.check_rounded, size: 34, color: Color(0xFF04310F)),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      const Text('Escaneo completo', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 22, height: 1.2, fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 8),
                      const SizedBox(
                        width: 220,
                        child: Text(
                          'Cubriste las 4 paredes y el techo. Calidad de malla: alta.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontFamily: 'SourceSans3', fontSize: 14.5, height: 1.4, color: Color(0xFFBEC8C9)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 468,
              left: AppSpace.screenH,
              right: AppSpace.screenH,
              child: Row(
                children: const [
                  _Metrica(valor: '18 m²', label: 'área estimada'),
                  SizedBox(width: 10),
                  _Metrica(valor: '7', label: 'objetos detectados'),
                  SizedBox(width: 10),
                  _Metrica(valor: '42 s', label: 'duración'),
                ],
              ),
            ),
            Positioned(
              left: AppSpace.screenH,
              right: AppSpace.screenH,
              bottom: AppSpace.lg,
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      onPressed: () => context.pushReplacement('/escaneo/procesando'),
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF7ED6E6), foregroundColor: const Color(0xFF00363F)),
                      child: const Text('Generar puntos seguros', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.pushReplacement('/escaneo'),
                    child: Text('Escanear de nuevo', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.75))),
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

class _Metrica extends StatelessWidget {
  const _Metrica({required this.valor, required this.label});
  final String valor, label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: AppRadius.rLg),
        child: Column(
          children: [
            Text(valor, style: const TextStyle(fontFamily: 'Archivo', fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 11.5, color: Color(0xFFBEC8C9))),
          ],
        ),
      ),
    );
  }
}
