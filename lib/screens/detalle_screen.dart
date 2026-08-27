import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/lugar.dart';
import '../state/app_providers.dart';
import '../theme/app_dimens.dart';
import '../theme/app_theme.dart';
import '../widgets/viewer3d.dart';

const _meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

String _fechaCorta(DateTime f) => '${f.day} ${_meses[f.month - 1]}';

class DetalleScreen extends ConsumerStatefulWidget {
  const DetalleScreen({super.key, required this.lugarId, this.puntoInicial});
  final String lugarId;
  final int? puntoInicial;

  @override
  ConsumerState<DetalleScreen> createState() => _DetalleScreenState();
}

class _DetalleScreenState extends ConsumerState<DetalleScreen> {
  int? _puntoActivo;

  @override
  void initState() {
    super.initState();
    _puntoActivo = widget.puntoInicial;
  }

  @override
  Widget build(BuildContext context) {
    final lugar = buscarLugar(ref.watch(lugaresProvider), widget.lugarId);
    if (lugar == null) return const Scaffold(body: SizedBox.shrink());

    final activo = lugar.puntos.any((p) => p.n == _puntoActivo) ? _puntoActivo : (lugar.puntos.isEmpty ? null : lugar.puntos.first.n);
    final punto = activo == null ? null : lugar.puntos.firstWhere((p) => p.n == activo);
    final safety = Theme.of(context).extension<RefugioSafety>()!;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1416),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Viewer3D(
                  puntos: lugar.puntos,
                  puntoActivo: activo,
                  onPuntoTap: (n) => setState(() => _puntoActivo = n),
                  showZoomControls: true,
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 86,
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
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.screenH, vertical: AppSpace.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BotonCirculo(icon: Icons.arrow_back_ios_new_rounded, onTap: () => context.pop()),
                        const SizedBox(width: AppSpace.xs),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(lugar.nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 17, height: 1.2, fontWeight: FontWeight.w600, color: Colors.white)),
                              Text(
                                '${lugar.categoria.label} · ${_fechaCorta(lugar.escaneadoEn)} · ${lugar.puntos.length} puntos',
                                style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 12, color: Colors.white60),
                              ),
                            ],
                          ),
                        ),
                        _BotonCirculo(icon: Icons.more_horiz_rounded, onTap: () => context.push('/lugares/${lugar.id}/editar')),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpace.screenH,
                  bottom: 20,
                  child: Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: const Color(0x59000000), borderRadius: AppRadius.rXl),
                    child: const Text('Arrastra para girar · toca un punto', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 12, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 400,
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.sm, AppSpace.screenH, AppSpace.sm),
            decoration: const BoxDecoration(
              color: Color(0xFF131C1E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 34, offset: Offset(0, -12))],
            ),
            child: punto == null
                ? const Center(child: Text('Este lugar no tiene puntos todavía.', style: TextStyle(fontFamily: 'SourceSans3', color: Colors.white70)))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: const Color(0xFF3A4749), borderRadius: BorderRadius.circular(2)))),
                      const SizedBox(height: AppSpace.sm),
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: lugar.puntos.length,
                          separatorBuilder: (context, _) => const SizedBox(width: 8),
                          itemBuilder: (context, i) {
                            final pt = lugar.puntos[i];
                            return _ChipPunto(punto: pt, activo: pt.n == activo, onTap: () => setState(() => _puntoActivo = pt.n));
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      Row(
                        children: [
                          Container(
                            height: 24,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: (punto.validado ? safety.safe : safety.caution).withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              punto.validado ? 'VALIDADO' : 'SUGERIDO',
                              style: TextStyle(fontFamily: 'SourceSans3', fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.88, color: punto.validado ? safety.safe : safety.caution),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(punto.confianza, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 13, color: Color(0xFFBEC8C9))),
                        ],
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(punto.nombre, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 24, height: 1.2, fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text(punto.explicacion, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 15.5, height: 1.55, color: Color(0xFFBEC8C9))),
                        ),
                      ),
                      Row(
                        children: [
                          _Metrica(valor: punto.distanciaPuerta, label: 'desde la puerta'),
                          const SizedBox(width: 10),
                          _Metrica(valor: punto.resistencia.label, label: 'resistencia'),
                          const SizedBox(width: 10),
                          _Metrica(valor: '${punto.riesgosCerca}', label: 'riesgos cerca', color: safety.danger),
                        ],
                      ),
                      const SizedBox(height: AppSpace.sm),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 52,
                              child: OutlinedButton(
                                onPressed: () => context.push('/lugares/${lugar.id}/editar'),
                                style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF3A4749)), foregroundColor: Colors.white),
                                child: const Text('Editar puntos'),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),
                          Expanded(
                            child: SizedBox(
                              height: 52,
                              child: FilledButton(
                                onPressed: () => context.push('/emergencia?lugarId=${lugar.id}&punto=${punto.n}'),
                                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFFD400), foregroundColor: const Color(0xFF101A1C)),
                                child: const Text('Modo emergencia', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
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
      color: const Color(0x73000000),
      shape: const CircleBorder(),
      child: InkWell(customBorder: const CircleBorder(), onTap: onTap, child: SizedBox(width: 44, height: 44, child: Icon(icon, color: Colors.white, size: 20))),
    );
  }
}

class _ChipPunto extends StatelessWidget {
  const _ChipPunto({required this.punto, required this.activo, required this.onTap});
  final Punto punto;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BoxBorder? borde = activo
        ? null
        : Border.all(color: punto.validado ? const Color(0xFF3A4749) : const Color(0xFF6D7A7C), width: punto.validado ? 1 : 1.5);
    return Material(
      color: activo ? const Color(0xFFFFD400) : Colors.transparent,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.rectangle, borderRadius: BorderRadius.circular(19), border: borde),
          child: Text('Punto ${punto.n}', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 13.5, fontWeight: FontWeight.w600, color: activo ? const Color(0xFF101A1C) : Colors.white)),
        ),
      ),
    );
  }
}

class _Metrica extends StatelessWidget {
  const _Metrica({required this.valor, required this.label, this.color});
  final String valor, label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFF1D2729), borderRadius: AppRadius.rMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(valor, style: TextStyle(fontFamily: 'SourceSans3', fontSize: 17, fontWeight: FontWeight.w700, color: color ?? Colors.white)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 12, color: Color(0xFFBEC8C9))),
          ],
        ),
      ),
    );
  }
}
