import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/app_providers.dart';
import '../theme/app_dimens.dart';
import '../widgets/viewer3d.dart';

class ResultadoScreen extends ConsumerWidget {
  const ResultadoScreen({super.key, required this.lugarId});
  final String lugarId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lugar = buscarLugar(ref.watch(lugaresProvider), lugarId);
    if (lugar == null) {
      return const Scaffold(backgroundColor: Color(0xFF0D1416), body: SizedBox.shrink());
    }
    final validados = lugar.puntosValidados;
    final sugeridos = lugar.puntosSugeridos;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1416),
      body: Column(
        children: [
          SizedBox(
            height: 470,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Viewer3D(puntos: lugar.puntos, showZoomControls: false),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 78,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [const Color(0xEB080D0F), const Color(0xEB080D0F).withValues(alpha: 0)],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.screenH, vertical: AppSpace.xs),
                    child: Row(
                      children: [
                        Text('modelo 3d · ${lugar.nombre}', style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.white70)),
                        const Spacer(),
                        Container(
                          height: 30,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: const Color(0x59000000), borderRadius: AppRadius.rXl),
                          child: const Text('arrastra para girar', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 12, color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: -22),
              padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.sm, AppSpace.screenH, AppSpace.lg),
              decoration: const BoxDecoration(
                color: Color(0xFF131C1E),
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 30, offset: Offset(0, -10))],
              ),
              child: Column(
                children: [
                  Container(width: 36, height: 4, decoration: BoxDecoration(color: const Color(0xFF3A4749), borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: AppSpace.md),
                  Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF5FD98B)),
                        child: const Icon(Icons.check_rounded, size: 16, color: Color(0xFF04310F)),
                      ),
                      const SizedBox(width: 10),
                      Text('Encontré ${lugar.puntos.length} puntos', style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 22, height: 1.2, fontWeight: FontWeight.w700, color: Colors.white)),
                    ],
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    '$validados validados con el modelo y $sugeridos sugeridos que conviene que confirmes tú mirando el cuarto.',
                    style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 14.5, height: 1.5, color: Color(0xFFBEC8C9)),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: FilledButton(
                            onPressed: () => context.pushReplacement('/lugares/${lugar.id}'),
                            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF7ED6E6), foregroundColor: const Color(0xFF00363F)),
                            child: const Text('Ver el lugar', style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(borderRadius: AppRadius.rMd, border: Border.all(color: const Color(0xFF3A4749))),
                        child: const Icon(Icons.ios_share_rounded, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
