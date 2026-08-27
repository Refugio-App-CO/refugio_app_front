import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/escena3d.dart';
import '../models/lugar.dart';
import '../state/app_providers.dart';
import '../theme/app_dimens.dart';
import '../widgets/common.dart';

/// La pantalla crítica: abre sin red, sin GPS y sin sesión, desde el último
/// modelo en caché. Si no llegan `lugarId`/`punto` por query params (ruta
/// disparada desde el FAB de Home o el gesto de agitar), cae al último
/// lugar visto o, en su defecto, al primero disponible.
class EmergenciaScreen extends ConsumerStatefulWidget {
  const EmergenciaScreen({super.key, this.lugarId, this.puntoN});
  final String? lugarId;
  final int? puntoN;

  @override
  ConsumerState<EmergenciaScreen> createState() => _EmergenciaScreenState();
}

class _EmergenciaScreenState extends ConsumerState<EmergenciaScreen> {
  int _segundos = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _segundos++));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lugares = ref.watch(lugaresProvider);
    final ultimoId = ref.watch(ultimoLugarIdProvider);
    Lugar? lugar = widget.lugarId != null ? buscarLugar(lugares, widget.lugarId!) : null;
    lugar ??= ultimoId != null ? buscarLugar(lugares, ultimoId) : null;
    lugar ??= lugares.isNotEmpty ? lugares.first : null;

    if (lugar == null || lugar.puntos.isEmpty) {
      return const _SinLugarCache();
    }

    Punto punto = lugar.puntos.first;
    for (final p in lugar.puntos) {
      if (p.n == widget.puntoN) punto = p;
    }
    if (widget.puntoN == null) {
      for (final p in lugar.puntos) {
        if (p.validado) {
          punto = p;
          break;
        }
      }
    }

    Mueble? riesgo;
    for (final m in mueblesSala) {
      if (m.riesgo) {
        riesgo = m;
        break;
      }
    }
    final metros = double.tryParse(punto.distanciaPuerta.replaceAll(' m', '').replaceAll(',', '.')) ?? 2.0;
    final pasos = (metros / 0.7).round().clamp(1, 99);
    final direccion = punto.posicionPiso.dx < 0 ? 'A TU IZQUIERDA' : 'A TU DERECHA';
    final minutos = _segundos ~/ 60;
    final segs = _segundos % 60;
    final cronometro = '${minutos.toString().padLeft(2, '0')}:${segs.toString().padLeft(2, '0')}';

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              const _BarraAlertaPulsante(),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.md, AppSpace.screenH, AppSpace.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SISMO EN CURSO · $cronometro', style: const TextStyle(fontFamily: 'Archivo', fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 2.1, color: Color(0xFFFFD400))),
                      const SizedBox(height: 10),
                      Text('VE AL PUNTO ${punto.n}', style: const TextStyle(fontFamily: 'Archivo', fontSize: 44, height: 1.02, fontWeight: FontWeight.w800, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(punto.nombre.toUpperCase(), style: const TextStyle(fontFamily: 'Archivo', fontSize: 28, height: 1.15, fontWeight: FontWeight.w800, color: Color(0xFFFFD400))),
                      const SizedBox(height: 14),
                      const Text('AGÁCHATE. CÚBRETE LA CABEZA. SUJÉTATE.', style: TextStyle(fontFamily: 'Archivo', fontSize: 21, height: 1.3, fontWeight: FontWeight.w600, color: Colors.white)),
                      const SizedBox(height: AppSpace.md),
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0A0A0A),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFFD400), width: 5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('planta del cuarto · alto contraste', style: TextStyle(fontFamily: 'monospace', fontSize: 10.5, color: Colors.white54)),
                              const SizedBox(height: AppSpace.sm),
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          PulsoHalo(
                                            color: const Color(0xFFFFD400),
                                            duration: const Duration(milliseconds: 1200),
                                            child: Container(
                                              width: 108,
                                              height: 108,
                                              alignment: Alignment.center,
                                              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFFD400)),
                                              child: Text('${punto.n}', style: const TextStyle(fontFamily: 'Archivo', fontSize: 52, fontWeight: FontWeight.w800, color: Colors.black)),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text('$pasos PASOS\n$direccion', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Archivo', fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                                        ],
                                      ),
                                    ),
                                    if (riesgo != null)
                                      Expanded(
                                        child: Center(
                                          child: Container(
                                            width: 92,
                                            height: 72,
                                            alignment: Alignment.center,
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              border: Border.all(color: const Color(0xFFFF5A4E), width: 4, style: BorderStyle.solid),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                'NO AQUÍ:\n${riesgo.nombre.toUpperCase()}',
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(fontFamily: 'Archivo', fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFFFF5A4E)),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      SizedBox(
                        width: double.infinity,
                        height: 74,
                        child: Material(
                          color: const Color(0xFFFFD400),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {},
                            child: const Center(child: Text('LLAMAR 123', style: TextStyle(fontFamily: 'Archivo', fontSize: 26, fontWeight: FontWeight.w800, color: Colors.black))),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
                          style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white, width: 3), foregroundColor: Colors.white),
                          child: const Text('SALIR DEL MODO', style: TextStyle(fontFamily: 'Archivo', fontSize: 20, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SinLugarCache extends StatelessWidget {
  const _SinLugarCache();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.screenH),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('AGÁCHATE. CÚBRETE LA CABEZA. SUJÉTATE.', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Archivo', fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: AppSpace.md),
              const Text(
                'Todavía no escaneas ningún lugar, así que no tenemos un punto guardado. Agáchate junto al mueble más macizo cerca de ti.',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'SourceSans3', fontSize: 15.5, color: Colors.white70),
              ),
              const SizedBox(height: AppSpace.lg),
              SizedBox(
                height: 56,
                child: OutlinedButton(
                  onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white, width: 3), foregroundColor: Colors.white),
                  child: const Text('SALIR DEL MODO', style: TextStyle(fontFamily: 'Archivo', fontSize: 20, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Barra de alerta de 14 dp que late (opacidad 1 → .35 → 1) en loop, 1000 ms.
class _BarraAlertaPulsante extends StatefulWidget {
  const _BarraAlertaPulsante();

  @override
  State<_BarraAlertaPulsante> createState() => _BarraAlertaPulsanteState();
}

class _BarraAlertaPulsanteState extends State<_BarraAlertaPulsante> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true);
  late final Animation<double> _a = Tween(begin: 1.0, end: 0.35).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _a, child: Container(height: 14, color: const Color(0xFFFFD400)));
  }
}
