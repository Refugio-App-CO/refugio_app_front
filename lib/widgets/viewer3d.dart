import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' show Matrix4, Vector3;

import '../models/escena3d.dart';
import '../models/lugar.dart';
import '../theme/app_dimens.dart';
import '../theme/app_theme.dart';

/// Un punto proyectado a pantalla + su profundidad de cámara (para
/// ordenar por profundidad y para saber si conviene atenuar lo lejano).
class _Proyeccion {
  const _Proyeccion(this.offset, this.depth);
  final Offset offset;
  final double depth;
}

/// Cámara isométrica interactiva: rotateX + rotateZ + escala + perspectiva,
/// igual que el prototipo CSS (ver README § Visor 3D), pero resuelta con un
/// único `Matrix4` aplicado a los vértices de cada caja.
class _Escena {
  _Escena({required this.girXDeg, required this.girZDeg, required this.escala, required this.size});

  final double girXDeg, girZDeg, escala;
  final Size size;

  static const double _persp = 1150;
  static const double _pxPerUnit = 0.92;

  late final Matrix4 _rotOnly = Matrix4.identity()
    ..scaleByDouble(escala, escala, escala, 1)
    ..rotateX(_rad(girXDeg))
    ..rotateZ(_rad(girZDeg));

  late final Matrix4 _view = Matrix4.identity()
    ..setEntry(3, 2, -1 / _persp)
    ..multiply(_rotOnly);

  static double _rad(double deg) => deg * math.pi / 180;

  Offset get _origin => Offset(size.width / 2, size.height * 0.44);

  _Proyeccion proyectar(double x, double y, double z) {
    final v = Vector3(x, y, z);
    final cam = _rotOnly.transform3(Vector3.copy(v));
    final proj = _view.transform3(Vector3.copy(v));
    final screen = _origin + Offset(proj.x * _pxPerUnit, -proj.y * _pxPerUnit);
    return _Proyeccion(screen, cam.z);
  }
}

class _Cara {
  const _Cara(this.puntos, this.depth, this.relleno, this.borde);
  final List<Offset> puntos;
  final double depth;
  final Color relleno;
  final Color borde;
}

class _Viewer3DPainter extends CustomPainter {
  _Viewer3DPainter({required this.escena, required this.muebles});

  final _Escena escena;
  final List<Mueble> muebles;

  static const _pisoFondo = Color(0xFF0B1416);
  static const _rejilla = Color(0x177ED6E6); // #7ED6E6 @9%
  static const _pisoBorde = Color(0x4D7ED6E6); // @30%
  static const _paredFondoFill = Color(0x087ED6E6); // @3%
  static const _paredFondoBorde = Color(0x247ED6E6); // @14%
  static const _paredIzqFill = Color(0x0C7ED6E6); // @4.5%
  static const _paredIzqBorde = Color(0x297ED6E6); // @16%

  static const _tapaNormal = Color(0xFF4E6C75);
  static const _frenteNormal = Color(0xFF35505A);
  static const _costadoNormal = Color(0xFF283E46);
  static const _bordeNormal = Color(0x8C7ED6E6); // @55%

  static const _tapaRiesgo = Color(0xFF7A4340);
  static const _frenteRiesgo = Color(0xFF5A302F);
  static const _costadoRiesgo = Color(0xFF462524);
  static const _bordeRiesgo = Color(0xCCFFA69E); // @80%

  @override
  void paint(Canvas canvas, Size size) {
    final caras = <_Cara>[];

    // Piso: x en [-160,160], y en [-140,140], z=0.
    const hw = pisoAncho / 2, hd = pisoProfundo / 2;
    final pisoCorners = [
      escena.proyectar(-hw, -hd, 0),
      escena.proyectar(hw, -hd, 0),
      escena.proyectar(hw, hd, 0),
      escena.proyectar(-hw, hd, 0),
    ];
    caras.add(_Cara(
      pisoCorners.map((p) => p.offset).toList(),
      pisoCorners.map((p) => p.depth).reduce((a, b) => a + b) / 4 - 1000, // siempre detrás
      _pisoFondo,
      _pisoBorde,
    ));

    // Pared del fondo: borde y = -hd, x en [-160,160], z en [0,210].
    final paredFondo = [
      escena.proyectar(-hw, -hd, 0),
      escena.proyectar(hw, -hd, 0),
      escena.proyectar(hw, -hd, paredAlto),
      escena.proyectar(-hw, -hd, paredAlto),
    ];
    caras.add(_Cara(
      paredFondo.map((p) => p.offset).toList(),
      paredFondo.map((p) => p.depth).reduce((a, b) => a + b) / 4 - 999,
      _paredFondoFill,
      _paredFondoBorde,
    ));

    // Pared izquierda: borde x = -hw, y en [-140,140], z en [0,210].
    final paredIzq = [
      escena.proyectar(-hw, -hd, 0),
      escena.proyectar(-hw, hd, 0),
      escena.proyectar(-hw, hd, paredAlto),
      escena.proyectar(-hw, -hd, paredAlto),
    ];
    caras.add(_Cara(
      paredIzq.map((p) => p.offset).toList(),
      paredIzq.map((p) => p.depth).reduce((a, b) => a + b) / 4 - 999,
      _paredIzqFill,
      _paredIzqBorde,
    ));

    // Muebles.
    for (final mueble in muebles) {
      final tapa = mueble.riesgo ? _tapaRiesgo : _tapaNormal;
      final frente = mueble.riesgo ? _frenteRiesgo : _frenteNormal;
      final costado = mueble.riesgo ? _costadoRiesgo : _costadoNormal;
      final borde = mueble.riesgo ? _bordeRiesgo : _bordeNormal;
      for (final caja in mueble.cajas) {
        caras.addAll(_cajaACaras(caja, tapa, frente, costado, borde));
      }
    }

    caras.sort((a, b) => a.depth.compareTo(b.depth));

    for (final cara in caras) {
      final path = Path()..addPolygon(cara.puntos, true);
      canvas.drawPath(path, Paint()..color = cara.relleno);
      if (cara.borde.a > 0) {
        canvas.drawPath(
          path,
          Paint()
            ..color = cara.borde
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }
    }

    _dibujarRejilla(canvas);
  }

  void _dibujarRejilla(Canvas canvas) {
    final paint = Paint()
      ..color = _rejilla
      ..strokeWidth = 1;
    const hw = pisoAncho / 2, hd = pisoProfundo / 2;
    for (double x = -hw; x <= hw + 0.01; x += 40) {
      final a = escena.proyectar(x, -hd, 0.5);
      final b = escena.proyectar(x, hd, 0.5);
      canvas.drawLine(a.offset, b.offset, paint);
    }
    for (double y = -hd; y <= hd + 0.01; y += 40) {
      final a = escena.proyectar(-hw, y, 0.5);
      final b = escena.proyectar(hw, y, 0.5);
      canvas.drawLine(a.offset, b.offset, paint);
    }
  }

  List<_Cara> _cajaACaras(CajaMueble c, Color tapa, Color frente, Color costado, Color borde) {
    final x0 = c.cx - c.w / 2, x1 = c.cx + c.w / 2;
    final y0 = c.cy - c.d / 2, y1 = c.cy + c.d / 2;
    final z0 = c.z0, z1 = c.z0 + c.h;

    _Cara cara(List<(double, double, double)> pts, Color fill) {
      final proy = pts.map((p) => escena.proyectar(p.$1, p.$2, p.$3)).toList();
      final depth = proy.map((p) => p.depth).reduce((a, b) => a + b) / proy.length;
      return _Cara(proy.map((p) => p.offset).toList(), depth, fill, borde);
    }

    return [
      // tapa (top)
      cara([(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)], tapa),
      // frente (cara que da hacia y+, "al frente" del cuarto)
      cara([(x0, y1, z0), (x1, y1, z0), (x1, y1, z1), (x0, y1, z1)], frente),
      // costado trasero
      cara([(x1, y0, z0), (x0, y0, z0), (x0, y0, z1), (x1, y0, z1)], costado),
      // costado izquierdo
      cara([(x0, y0, z0), (x0, y1, z0), (x0, y1, z1), (x0, y0, z1)], costado),
      // costado derecho
      cara([(x1, y1, z0), (x1, y0, z0), (x1, y0, z1), (x1, y1, z1)], costado),
    ];
  }

  @override
  bool shouldRepaint(covariant _Viewer3DPainter oldDelegate) =>
      oldDelegate.escena.girXDeg != escena.girXDeg || oldDelegate.escena.girZDeg != escena.girZDeg || oldDelegate.escena.escala != escena.escala;
}

/// Visor 3D isométrico con gesto de arrastre (rotar) y zoom. Los marcadores
/// de punto y las etiquetas de mueble van como widgets posicionados encima
/// del `CustomPainter` para conservar hit-testing y accesibilidad nativos.
class Viewer3D extends StatefulWidget {
  Viewer3D({
    super.key,
    required this.puntos,
    this.puntoActivo,
    this.onPuntoTap,
    this.showZoomControls = false,
    List<Mueble>? muebles,
    this.showEtiquetas = true,
    this.interactive = true,
    this.playEntryAnimation = true,
  }) : muebles = muebles ?? mueblesSala;

  final List<Punto> puntos;
  final int? puntoActivo;
  final ValueChanged<int>? onPuntoTap;
  final bool showZoomControls;
  final List<Mueble> muebles;
  final bool showEtiquetas;

  /// false para miniaturas dentro de listas: sin gesto de arrastre (para no
  /// pelear con el scroll) y sin animación de entrada.
  final bool interactive;
  final bool playEntryAnimation;

  @override
  State<Viewer3D> createState() => _Viewer3DState();
}

class _Viewer3DState extends State<Viewer3D> with SingleTickerProviderStateMixin {
  static const double _girXInicial = 54, _girZInicial = -24, _escalaInicial = 0.78;
  static const double _girXEntrada = 72, _girZEntrada = -60, _escalaEntrada = 0.62;

  late double _girX, _girZ, _escala;
  late final AnimationController _entrada = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void initState() {
    super.initState();
    if (!widget.playEntryAnimation) {
      _girX = _girXInicial;
      _girZ = _girZInicial;
      _escala = _escalaInicial;
      return;
    }
    _girX = _girXEntrada;
    _girZ = _girZEntrada;
    _escala = _escalaEntrada;
    final curva = CurvedAnimation(parent: _entrada, curve: const Cubic(0.18, 0.72, 0.2, 1));
    curva.addListener(() {
      setState(() {
        _girX = _lerp(_girXEntrada, _girXInicial, curva.value);
        _girZ = _lerp(_girZEntrada, _girZInicial, curva.value);
        _escala = _lerp(_escalaEntrada, _escalaInicial, curva.value);
      });
    });
    _entrada.forward();
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  void dispose() {
    _entrada.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails d) {
    setState(() {
      _girZ += d.delta.dx * 0.45;
      _girX = (_girX + d.delta.dy * 0.30).clamp(24.0, 82.0);
    });
  }

  void _zoom(double delta) {
    setState(() => _escala = (_escala + delta).clamp(0.55, 0.95));
  }

  @override
  Widget build(BuildContext context) {
    final safety = Theme.of(context).extension<RefugioSafety>()!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final escena = _Escena(girXDeg: _girX, girZDeg: _girZ, escala: _escala, size: size);
        return Container(
          color: safety.renderBackground,
          child: Stack(
            fit: StackFit.expand,
            children: [
              widget.interactive
                  ? GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanUpdate: _onPanUpdate,
                      child: CustomPaint(painter: _Viewer3DPainter(escena: escena, muebles: widget.muebles)),
                    )
                  : CustomPaint(painter: _Viewer3DPainter(escena: escena, muebles: widget.muebles)),
              if (widget.showEtiquetas)
                for (final mueble in widget.muebles) _EtiquetaMueble(escena: escena, mueble: mueble),
              for (final punto in widget.puntos)
                _MarcadorPunto(
                  escena: escena,
                  punto: punto,
                  seleccionado: punto.n == widget.puntoActivo,
                  onTap: !widget.interactive || widget.onPuntoTap == null ? null : () => widget.onPuntoTap!(punto.n),
                ),
              if (widget.showZoomControls)
                Positioned(
                  right: AppSpace.md,
                  bottom: 58,
                  child: Column(
                    children: [
                      _BotonZoom(icon: Icons.add, onTap: () => _zoom(0.10)),
                      const SizedBox(height: AppSpace.xs),
                      _BotonZoom(icon: Icons.remove, onTap: () => _zoom(-0.12)),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _BotonZoom extends StatelessWidget {
  const _BotonZoom({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x80000000),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(width: 48, height: 48, child: Icon(icon, color: Colors.white, size: AppSize.icon)),
      ),
    );
  }
}

class _EtiquetaMueble extends StatelessWidget {
  const _EtiquetaMueble({required this.escena, required this.mueble});
  final _Escena escena;
  final Mueble mueble;

  @override
  Widget build(BuildContext context) {
    final safety = Theme.of(context).extension<RefugioSafety>()!;
    final proy = escena.proyectar(mueble.etiquetaX, mueble.etiquetaY, mueble.alturaMax + 36);
    return Positioned(
      left: proy.offset.dx,
      top: proy.offset.dy,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: IgnorePointer(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: const Color(0xDB080E10), borderRadius: BorderRadius.circular(6)),
            child: Text(
              mueble.nombre.toUpperCase(),
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: mueble.riesgo ? safety.danger : Colors.white70,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MarcadorPunto extends StatelessWidget {
  const _MarcadorPunto({required this.escena, required this.punto, required this.seleccionado, this.onTap});
  final _Escena escena;
  final Punto punto;
  final bool seleccionado;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final safety = Theme.of(context).extension<RefugioSafety>()!;
    final proy = escena.proyectar(punto.posicionPiso.dx, punto.posicionPiso.dy, 14);
    final diametro = seleccionado ? AppSize.pointMarkerSelected : 42.0;
    final fuente = seleccionado ? 22.0 : 16.0;

    BoxDecoration decoracion;
    if (seleccionado) {
      decoracion = BoxDecoration(
        shape: BoxShape.circle,
        color: safety.alertHiVis.withValues(alpha: 0.28),
        border: Border.all(color: safety.alertHiVis, width: 4),
        boxShadow: [BoxShadow(color: safety.alertHiVis.withValues(alpha: 0.10), spreadRadius: 14)],
      );
    } else if (punto.validado) {
      decoracion = BoxDecoration(
        shape: BoxShape.circle,
        color: safety.pointValidated.withValues(alpha: 0.14),
        border: Border.all(color: safety.pointValidated.withValues(alpha: 0.75), width: 3),
      );
    } else {
      decoracion = BoxDecoration(shape: BoxShape.circle, border: Border.all(color: safety.pointSuggested.withValues(alpha: 0.6), width: 2));
    }

    return Positioned(
      left: proy.offset.dx,
      top: proy.offset.dy,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: diametro,
            height: diametro,
            alignment: Alignment.center,
            decoration: decoracion,
            child: Text(
              '${punto.n}',
              style: TextStyle(fontFamily: 'Archivo', fontWeight: FontWeight.w800, fontSize: fuente, color: safety.onAlertHiVis),
            ),
          ),
        ),
      ),
    );
  }
}
