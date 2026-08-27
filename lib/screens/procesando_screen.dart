import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/seed_data.dart';
import '../models/lugar.dart';
import '../state/app_providers.dart';
import '../state/escaneo_controller.dart';
import '../theme/app_dimens.dart';
import '../widgets/viewer3d.dart';

class _Hito {
  const _Hito(this.umbral, this.texto);
  final int umbral;
  final String texto;
}

const _hitos = [
  _Hito(22, 'Modelo 3D reconstruido'),
  _Hito(48, 'Muebles clasificados (7)'),
  _Hito(76, 'Calculando triángulos de refugio'),
  _Hito(96, 'Marcando objetos que pueden caer'),
];

class ProcesandoScreen extends ConsumerStatefulWidget {
  const ProcesandoScreen({super.key});

  @override
  ConsumerState<ProcesandoScreen> createState() => _ProcesandoScreenState();
}

class _ProcesandoScreenState extends ConsumerState<ProcesandoScreen> {
  bool _navegando = false;

  void _revisarCompletado(int p) {
    if (p >= 100 && !_navegando) {
      _navegando = true;
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        final lugar = Lugar(
          id: 'lugar-${DateTime.now().millisecondsSinceEpoch}',
          nombre: 'Sala del apartamento',
          categoria: Categoria.hogar,
          escaneadoEn: DateTime.now(),
          areaM2: 18,
          objetosDetectados: 7,
          duracionEscaneo: const Duration(seconds: 42),
          rutaMalla: 'malla/nuevo.mesh',
          puntos: puntosSalaApartamento(),
        );
        ref.read(lugaresProvider.notifier).agregar(lugar);
        ref.read(ultimoLugarIdProvider.notifier).state = lugar.id;
        context.pushReplacement('/escaneo/resultado/${lugar.id}');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(procesandoControllerProvider);
    _revisarCompletado(p);
    final faltan = (100 - p) / 12 < 1 ? 1 : ((100 - p) / 12).round();

    return Scaffold(
      backgroundColor: const Color(0xFF0D1416),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 36, 20, 0),
              child: ClipRRect(
                borderRadius: AppRadius.rXl,
                child: SizedBox(
                  height: 280,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Viewer3D(puntos: [], interactive: false, showZoomControls: false),
                      _BarraLuz(progreso: p),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.lg, AppSpace.screenH, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Buscando tus puntos seguros', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 26, height: 1.2, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 10),
                  const Text(
                    'Medimos qué muebles resisten una carga y dónde queda espacio libre al lado.',
                    style: TextStyle(fontFamily: 'SourceSans3', fontSize: 15.5, height: 1.5, color: Color(0xFFBEC8C9)),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  for (final h in _hitos) ...[
                    _FilaChecklist(hito: h, hecho: p >= h.umbral),
                    if (h != _hitos.last) const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.screenH),
              child: Column(
                children: [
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
                  Text(
                    'Faltan unos $faltan segundos. Puedes salir: te avisamos al terminar.',
                    style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 13.5, color: Color(0xFFBEC8C9)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.md, AppSpace.screenH, AppSpace.lg),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => context.go('/home'),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF3A4749)), foregroundColor: Colors.white),
                  child: const Text('Seguir en segundo plano'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarraLuz extends StatefulWidget {
  const _BarraLuz({required this.progreso});
  final int progreso;

  @override
  State<_BarraLuz> createState() => _BarraLuzState();
}

class _BarraLuzState extends State<_BarraLuz> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Align(
          alignment: Alignment(0, -1 + 2 * _c.value),
          child: Container(
            height: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Colors.transparent, Color(0xFF7ED6E6), Colors.transparent]),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilaChecklist extends StatelessWidget {
  const _FilaChecklist({required this.hito, required this.hecho});
  final _Hito hito;
  final bool hecho;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AnimatedContainer(
          duration: AppMotion.base,
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: hecho ? const Color(0xFF5FD98B) : Colors.transparent,
            border: hecho ? null : Border.all(color: const Color(0xFF3A4749), width: 2),
          ),
          child: hecho ? const Icon(Icons.check_rounded, size: 16, color: Color(0xFF04310F)) : null,
        ),
        const SizedBox(width: 12),
        Text(
          hecho ? hito.texto : '${hito.texto}…',
          style: TextStyle(fontFamily: 'SourceSans3', fontSize: 15.5, color: hecho ? const Color(0xFFE3E9EA) : const Color(0xFF6D7A7C)),
        ),
      ],
    );
  }
}
