import 'package:flutter/material.dart';

import '../models/lugar.dart';
import '../theme/app_theme.dart';

/// "hace 3 días", "ayer", "hace 2 semanas" — copy en español colombiano.
String tiempoRelativo(DateTime fecha) {
  final diff = DateTime.now().difference(fecha);
  if (diff.inHours < 20) return 'hoy';
  if (diff.inDays <= 1) return 'ayer';
  if (diff.inDays < 14) return 'hace ${diff.inDays} días';
  if (diff.inDays < 60) return 'hace ${(diff.inDays / 7).floor()} semanas';
  return 'hace ${(diff.inDays / 30).floor()} meses';
}

/// Eyebrow / etiqueta de sección: 11 px w700, letter-spacing .12em, mayúsculas, primary.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontFamily: 'SourceSans3',
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.32,
        color: color ?? scheme.primary,
      ),
    );
  }
}

class CategoriaBadge extends StatelessWidget {
  const CategoriaBadge(this.categoria, {super.key});

  final Categoria categoria;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (categoria) {
      Categoria.hogar => (const Color(0xFFCEE9DA), const Color(0xFF4C6358)),
      Categoria.trabajo => (const Color(0xFFB4E9F3), const Color(0xFF00363F)),
      Categoria.estudio => (const Color(0xFFFBEFB8), const Color(0xFF5A4800)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
      child: Text(
        categoria.label.toUpperCase(),
        style: TextStyle(fontFamily: 'SourceSans3', fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.05, color: fg),
      ),
    );
  }
}

/// Estado de un lugar: "N puntos seguros" (safe) o "N puntos · M por confirmar" (caution).
class EstadoLugar extends StatelessWidget {
  const EstadoLugar({super.key, required this.lugar});

  final Lugar lugar;

  @override
  Widget build(BuildContext context) {
    final safety = Theme.of(context).extension<RefugioSafety>()!;
    final total = lugar.puntos.length;
    final sugeridos = lugar.puntosSugeridos;
    final esSafe = sugeridos == 0;
    final s = total == 1 ? '' : 's';
    final texto = lugar.puntos.isEmpty
        ? 'Sin puntos aún'
        : esSafe
            ? '$total punto$s seguro$s'
            : '$total punto$s · $sugeridos por confirmar';
    return Text(
      texto,
      style: TextStyle(
        fontFamily: 'SourceSans3',
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: esSafe ? safety.safe : safety.caution,
      ),
    );
  }
}

/// Círculo con check — usado en checklists de permiso de cámara y procesando.
class CheckCircle extends StatelessWidget {
  const CheckCircle({super.key, required this.color, required this.onColor, this.size = 22});

  final Color color;
  final Color onColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(Icons.check_rounded, color: onColor, size: size * 0.62),
    );
  }
}

/// Texto que parpadea entre opacidad 1 → .35 → 1 en loop ("Cargando…").
class TextoLatiendo extends StatefulWidget {
  const TextoLatiendo(this.text, {super.key, required this.style, this.duration = const Duration(milliseconds: 1300)});

  final String text;
  final TextStyle style;
  final Duration duration;

  @override
  State<TextoLatiendo> createState() => _TextoLatiendoState();
}

class _TextoLatiendoState extends State<TextoLatiendo> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration)..repeat(reverse: true);
  late final Animation<double> _a = Tween(begin: 1.0, end: 0.35).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _a, child: Text(widget.text, style: widget.style));
  }
}

/// Halo que pulsa 0 → 26 px y se desvanece, en loop.
class PulsoHalo extends StatefulWidget {
  const PulsoHalo({super.key, required this.child, required this.color, this.duration = const Duration(milliseconds: 2600), this.maxSpread = 26});

  final Widget child;
  final Color color;
  final Duration duration;
  final double maxSpread;

  @override
  State<PulsoHalo> createState() => _PulsoHaloState();
}

class _PulsoHaloState extends State<PulsoHalo> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration)..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: widget.color.withValues(alpha: (1 - t) * 0.35), spreadRadius: widget.maxSpread * t),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
