import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/app_providers.dart';
import '../theme/app_dimens.dart';
import '../theme/app_theme.dart';

class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(usuarioProvider);
    final lugares = ref.watch(lugaresProvider);
    final safety = Theme.of(context).extension<RefugioSafety>()!;
    final puntosValidados = lugares.fold<int>(0, (a, l) => a + l.puntosValidados);
    final puntosPorConfirmar = lugares.fold<int>(0, (a, l) => a + l.puntosSugeridos);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9F9),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.lg, AppSpace.screenH, AppSpace.md),
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFCEE9DA)),
                  child: Text(usuario.iniciales, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFF2A4A38))),
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(usuario.nombre, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 22, height: 1.2, fontWeight: FontWeight.w700, color: Color(0xFF101A1C))),
                      const SizedBox(height: 2),
                      Text(usuario.correo, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 13.5, color: Color(0xFF404C4E))),
                      Text('${usuario.ciudad} · sangre ${usuario.tipoSangre}', style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 13.5, color: Color(0xFF404C4E))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: 14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: AppRadius.rLg),
              child: Row(
                children: [
                  _Metrica(cifra: '${lugares.length}', label: 'lugares'),
                  const _Separador(),
                  _Metrica(cifra: '$puntosValidados', label: 'puntos seguros', color: safety.safe),
                  const _Separador(),
                  _Metrica(cifra: '$puntosPorConfirmar', label: 'por confirmar', color: safety.caution),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: AppRadius.rMd),
              child: Column(
                children: [
                  _FilaSwitch(label: 'Alertas de sismo', provider: alertasSismoProvider),
                  const Divider(height: 1, color: Color(0xFFEDF2F3)),
                  _FilaSwitch(label: 'Agitar para emergencia', provider: agitarEmergenciaProvider),
                  const Divider(height: 1, color: Color(0xFFEDF2F3)),
                  const _FilaValor(label: 'Idioma', valor: 'Español ›'),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 56,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: AppRadius.rMd, border: Border.all(color: const Color(0xFFDCE4E5))),
                    child: Row(
                      children: [
                        for (final c in usuario.contactos)
                          Expanded(
                            child: Text('${c.nombre} / ${c.relacion} · ${c.telefono}', style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 14.5, fontWeight: FontWeight.w600, color: Color(0xFF101A1C))),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.xs),
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(borderRadius: AppRadius.rMd, border: Border.all(color: const Color(0xFF6D7A7C), width: 1.5, style: BorderStyle.solid)),
                  child: const Icon(Icons.add, color: Color(0xFF404C4E)),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xl),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () {
                  ref.read(sesionProvider.notifier).state = false;
                  context.go('/splash');
                },
                style: OutlinedButton.styleFrom(backgroundColor: Colors.white, side: const BorderSide(color: Color(0xFFDCE4E5)), foregroundColor: const Color(0xFFB3261E)),
                child: const Text('Cerrar sesión'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metrica extends StatelessWidget {
  const _Metrica({required this.cifra, required this.label, this.color});
  final String cifra, label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(cifra, style: TextStyle(fontFamily: 'SourceSans3', fontSize: 20, fontWeight: FontWeight.w700, color: color ?? const Color(0xFF101A1C))),
          const SizedBox(height: 2),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 12.5, color: Color(0xFF404C4E))),
        ],
      ),
    );
  }
}

class _Separador extends StatelessWidget {
  const _Separador();
  @override
  Widget build(BuildContext context) => Container(width: 1, height: 34, color: const Color(0xFFEDF2F3));
}

class _FilaSwitch extends ConsumerWidget {
  const _FilaSwitch({required this.label, required this.provider});
  final String label;
  final StateProvider<bool> provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final valor = ref.watch(provider);
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 15, color: Color(0xFF101A1C)))),
            Switch(
              value: valor,
              activeTrackColor: const Color(0xFF14606E),
              inactiveTrackColor: const Color(0xFFC4CFD0),
              onChanged: (v) => ref.read(provider.notifier).state = v,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaValor extends StatelessWidget {
  const _FilaValor({required this.label, required this.valor});
  final String label, valor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 15, color: Color(0xFF101A1C))),
            Text(valor, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 14, color: Color(0xFF6D7A7C))),
          ],
        ),
      ),
    );
  }
}
