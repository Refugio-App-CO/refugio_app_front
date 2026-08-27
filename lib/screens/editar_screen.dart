import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/lugar.dart';
import '../state/app_providers.dart';
import '../theme/app_dimens.dart';
import '../theme/app_theme.dart';

/// Nota: esta pantalla sigue usando el mapa plano del prototipo anterior, no
/// el visor 3D — así lo pide el README explícitamente (decisión pendiente
/// del cliente sobre si debe migrar al mismo visor de Detalle).
class EditarScreen extends ConsumerStatefulWidget {
  const EditarScreen({super.key, required this.lugarId});
  final String lugarId;

  @override
  ConsumerState<EditarScreen> createState() => _EditarScreenState();
}

class _EditarScreenState extends ConsumerState<EditarScreen> {
  late final TextEditingController _nombreCtrl;
  Categoria? _categoria;
  bool _inicializado = false;

  @override
  Widget build(BuildContext context) {
    final lugar = buscarLugar(ref.watch(lugaresProvider), widget.lugarId);
    if (lugar == null) return const Scaffold(body: SizedBox.shrink());
    if (!_inicializado) {
      _nombreCtrl = TextEditingController(text: lugar.nombre);
      _categoria = lugar.categoria;
      _inicializado = true;
    }
    final safety = Theme.of(context).extension<RefugioSafety>()!;

    void guardar() {
      ref.read(lugaresProvider.notifier).actualizar(lugar.copyWith(nombre: _nombreCtrl.text.trim(), categoria: _categoria));
      context.pop();
    }

    void agregarPunto() {
      ref.read(lugaresProvider.notifier).agregarPunto(lugar.id);
    }

    void quitarPunto(int n) {
      ref.read(lugaresProvider.notifier).quitarPunto(lugar.id, n);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF101A1C),
      body: Column(
        children: [
          SizedBox(
            height: 374,
            width: double.infinity,
            child: _MapaPlano(puntos: lugar.puntos, onTocarPiso: agregarPunto),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF131C1E),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.sm, AppSpace.screenH, AppSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: const Color(0xFF3A4749), borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: AppSpace.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Editar lugar', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                      TextButton(
                        onPressed: guardar,
                        child: const Text('Guardar', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF7ED6E6))),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Container(
                    height: 58,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(borderRadius: AppRadius.rMd, border: Border.all(color: const Color(0xFF7ED6E6), width: 1.5)),
                    child: TextField(
                      controller: _nombreCtrl,
                      style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 16, color: Colors.white),
                      cursorColor: const Color(0xFF7ED6E6),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Row(
                    children: Categoria.values.map((c) {
                      final activo = c == _categoria;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Material(
                          color: activo ? const Color(0xFFCEE9DA) : Colors.transparent,
                          shape: StadiumBorder(side: activo ? BorderSide.none : const BorderSide(color: Color(0xFF3A4749))),
                          child: InkWell(
                            customBorder: const StadiumBorder(),
                            onTap: () => setState(() => _categoria = c),
                            child: Container(
                              height: 34,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              alignment: Alignment.center,
                              child: Text(c.label, style: TextStyle(fontFamily: 'SourceSans3', fontSize: 13.5, fontWeight: FontWeight.w600, color: activo ? const Color(0xFF17311F) : Colors.white70)),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpace.md),
                  Text('Puntos seguros · ${lugar.puntos.length}', style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.3, color: Color(0xFF7ED6E6))),
                  const SizedBox(height: AppSpace.sm),
                  Expanded(
                    child: ListView.separated(
                      itemCount: lugar.puntos.length,
                      separatorBuilder: (context, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final p = lugar.puntos[i];
                        return Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: const Color(0xFF1D2729), borderRadius: AppRadius.rMd),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF283136)),
                                child: Text('${p.n}', style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.nombre, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 15.5, fontWeight: FontWeight.w600, color: Colors.white)),
                                    Text(p.validado ? 'validado' : 'sugerido', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 12.5, fontWeight: FontWeight.w600, color: p.validado ? safety.safe : safety.caution)),
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: 36,
                                child: OutlinedButton(
                                  onPressed: () => quitarPunto(p.n),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: safety.danger),
                                    foregroundColor: safety.danger,
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    minimumSize: const Size(0, 36),
                                  ),
                                  child: const Text('Quitar', style: TextStyle(fontSize: 13)),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: agregarPunto,
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF7ED6E6), width: 1.5, style: BorderStyle.solid), foregroundColor: const Color(0xFF7ED6E6)),
                      child: const Text('Añadir punto manualmente'),
                    ),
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

class _MapaPlano extends StatelessWidget {
  const _MapaPlano({required this.puntos, required this.onTocarPiso});
  final List<Punto> puntos;
  final VoidCallback onTocarPiso;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTocarPiso,
      child: Container(
        color: const Color(0xFF101A1C),
        child: CustomPaint(
          painter: _RayasEditarPainter(),
          child: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.sm, AppSpace.screenH, 0),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(color: const Color(0xFFFFD400), borderRadius: AppRadius.rXl),
                    child: const Text('Modo edición · toca el piso para añadir', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF101A1C))),
                  ),
                ),
              ),
              for (final p in puntos)
                Positioned(
                  left: 195 + p.posicionPiso.dx * 0.85 - 32,
                  top: 190 + p.posicionPiso.dy * 0.85 - 32,
                  child: Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFFD400).withValues(alpha: p.validado ? 0.22 : 0.10),
                      border: Border.all(color: const Color(0xFFFFD400).withValues(alpha: p.validado ? 0.85 : 0.5), width: p.validado ? 3 : 2),
                    ),
                    child: Text('${p.n}', style: const TextStyle(fontFamily: 'Archivo', fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF101A1C))),
                  ),
                ),
              Positioned(
                right: 40,
                bottom: 40,
                child: GestureDetector(
                  onTap: onTocarPiso,
                  child: Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF7ED6E6), width: 2, style: BorderStyle.solid)),
                    child: const Icon(Icons.add, color: Color(0xFF7ED6E6)),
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

class _RayasEditarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 1;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(45 * 3.14159265 / 180);
    final diag = size.width + size.height;
    for (double x = -diag; x < diag; x += 16) {
      canvas.drawLine(Offset(x, -diag), Offset(x, diag), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
