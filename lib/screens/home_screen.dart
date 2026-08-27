import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/lugar.dart';
import '../state/app_providers.dart';
import '../theme/app_dimens.dart';
import '../widgets/common.dart';
import '../widgets/viewer3d.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Categoria? _filtro;

  @override
  Widget build(BuildContext context) {
    final lugares = ref.watch(lugaresProvider);
    final usuario = ref.watch(usuarioProvider);
    final primerNombre = usuario.nombre.split(' ').first;
    final filtrados = _filtro == null ? lugares : lugares.where((l) => l.categoria == _filtro).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9F9),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.md, AppSpace.screenH, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Buenos días, $primerNombre', style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 14, color: Color(0xFF404C4E))),
                        const SizedBox(height: 2),
                        const Text('Tus lugares', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 28, height: 1.2, fontWeight: FontWeight.w700, color: Color(0xFF101A1C))),
                      ],
                    ),
                  ),
                  PulsoHalo(
                    color: const Color(0xFFFFD400),
                    child: Material(
                      color: const Color(0xFFFFD400),
                      shape: const CircleBorder(),
                      elevation: 1,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => context.push('/emergencia'),
                        child: const SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(Icons.warning_rounded, color: Colors.black, size: 22),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.md, AppSpace.screenH, 0),
              child: Material(
                color: const Color(0xFF14606E),
                borderRadius: AppRadius.rXl,
                child: InkWell(
                  borderRadius: AppRadius.rXl,
                  onTap: () => context.push('/escaneo'),
                  child: Container(
                    height: 104,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: AppRadius.rMd),
                          child: const Icon(Icons.crop_free_rounded, color: Colors.white, size: 26),
                        ),
                        const SizedBox(width: AppSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Text('Escanear un lugar nuevo', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 20, height: 1.25, fontWeight: FontWeight.w600, color: Colors.white)),
                              SizedBox(height: 4),
                              Text('40 segundos · sala, cuarto u oficina', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 14, color: Color(0xFFB4E9F3))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.md, AppSpace.screenH, 0),
              child: SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _Chip(label: 'Todos · ${lugares.length}', activo: _filtro == null, onTap: () => setState(() => _filtro = null)),
                    const SizedBox(width: 8),
                    ...Categoria.values.map((c) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _Chip(label: c.label, activo: _filtro == c, onTap: () => setState(() => _filtro = _filtro == c ? null : c)),
                        )),
                  ],
                ),
              ),
            ),
            Expanded(
              child: filtrados.isEmpty
                  ? _EmptyState(sinCuenta: !ref.watch(sesionProvider))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.md, AppSpace.screenH, AppSpace.md),
                      itemCount: filtrados.length,
                      separatorBuilder: (context, _) => const SizedBox(height: AppSpace.listGap),
                      itemBuilder: (context, i) => _TarjetaLugar(lugar: filtrados[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.activo, required this.onTap});
  final String label;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: activo ? const Color(0xFF101A1C) : Colors.white,
      shape: StadiumBorder(side: activo ? BorderSide.none : const BorderSide(color: Color(0xFFDCE4E5))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: 36,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(label, style: TextStyle(fontFamily: 'SourceSans3', fontSize: 13.5, fontWeight: FontWeight.w600, color: activo ? Colors.white : const Color(0xFF101A1C))),
        ),
      ),
    );
  }
}

class _TarjetaLugar extends StatelessWidget {
  const _TarjetaLugar({required this.lugar});
  final Lugar lugar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: AppRadius.rLg,
      elevation: 1,
      shadowColor: const Color(0x1A101A1C),
      child: InkWell(
        borderRadius: AppRadius.rLg,
        onTap: () => context.push('/lugares/${lugar.id}'),
        child: Container(
          padding: const EdgeInsets.all(AppSpace.sm),
          decoration: BoxDecoration(borderRadius: AppRadius.rLg, border: Border.all(color: const Color(0xFFDCE4E5))),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: AppRadius.rMd,
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child: Viewer3D(puntos: lugar.puntos, interactive: false, playEntryAnimation: false, showEtiquetas: false),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CategoriaBadge(lugar.categoria),
                        const SizedBox(width: 8),
                        Text(tiempoRelativo(lugar.escaneadoEn), style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 12.5, color: Color(0xFF6D7A7C))),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(lugar.nombre, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 18, height: 1.2, fontWeight: FontWeight.w600, color: Color(0xFF101A1C))),
                    const SizedBox(height: 4),
                    EstadoLugar(lugar: lugar),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.sinCuenta});
  final bool sinCuenta;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpace.screenH),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: AppRadius.rXl,
          border: Border.all(color: const Color(0xFFA9B7B9), width: 1.5, style: BorderStyle.solid),
        ),
        child: Column(
          children: [
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(color: const Color(0xFFF6F9F9), borderRadius: AppRadius.rLg),
              child: const Icon(Icons.meeting_room_outlined, size: 56, color: Color(0xFFA9B7B9)),
            ),
            const SizedBox(height: AppSpace.md),
            const Text('Aún no tienes lugares', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFF101A1C))),
            const SizedBox(height: 8),
            const Text(
              'Escanea el sitio donde pasas más tiempo despierto. Si duermes en casa, empieza por tu cuarto.',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'SourceSans3', fontSize: 14.5, height: 1.4, color: Color(0xFF404C4E)),
            ),
          ],
        ),
      ),
    );
  }
}
