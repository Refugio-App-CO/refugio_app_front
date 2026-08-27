import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_dimens.dart';
import '../widgets/common.dart';

class _Guia {
  const _Guia(this.numero, this.titulo, this.meta);
  final int numero;
  final String titulo;
  final String meta;
}

const _guias = [
  _Guia(1, 'Agacharse, cubrirse, sujetarse', '2 min · guía oficial UNGRD'),
  _Guia(2, 'Qué anclar a la pared hoy mismo', '3 min · checklist de 6 muebles'),
  _Guia(3, 'Tu kit de 72 horas', '4 min · lista imprimible'),
  _Guia(4, 'Después del sismo: réplicas', '2 min'),
];

class AprenderScreen extends StatelessWidget {
  const AprenderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9F9),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.md, AppSpace.screenH, AppSpace.md),
          children: [
            const Eyebrow('3 minutos hoy'),
            const SizedBox(height: 6),
            const Text('Aprender', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 28, height: 1.2, fontWeight: FontWeight.w700, color: Color(0xFF101A1C))),
            const SizedBox(height: AppSpace.md),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              decoration: BoxDecoration(color: const Color(0xFF14606E), borderRadius: AppRadius.rXl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Eyebrow('Simulacro', color: Color(0xFFB4E9F3)),
                  const SizedBox(height: 8),
                  const Text('Practica llegar a tu punto en 8 segundos', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 20, height: 1.25, fontWeight: FontWeight.w600, color: Colors.white)),
                  const SizedBox(height: AppSpace.md),
                  SizedBox(
                    height: 46,
                    child: FilledButton(
                      onPressed: () => context.push('/emergencia'),
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFFD400), foregroundColor: const Color(0xFF101A1C)),
                      child: const Text('Empezar simulacro', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            for (final g in _guias) ...[
              _FilaGuia(guia: g),
              if (g != _guias.last) const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilaGuia extends StatelessWidget {
  const _FilaGuia({required this.guia});
  final _Guia guia;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: AppRadius.rLg,
      child: InkWell(
        borderRadius: AppRadius.rLg,
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Próximamente'))),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(borderRadius: AppRadius.rLg, border: Border.all(color: const Color(0xFFDCE4E5))),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: const Color(0xFFEDF2F3), borderRadius: AppRadius.rMd),
                child: Text('${guia.numero}', style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF14606E))),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(guia.titulo, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 15.5, height: 1.25, fontWeight: FontWeight.w600, color: Color(0xFF101A1C))),
                    const SizedBox(height: 2),
                    Text(guia.meta, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 12.5, color: Color(0xFF6D7A7C))),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF6D7A7C)),
            ],
          ),
        ),
      ),
    );
  }
}
