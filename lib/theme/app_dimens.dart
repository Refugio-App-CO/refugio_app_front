import 'package:flutter/material.dart';

/// Espaciado — base 4.
abstract final class AppSpace {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Margen lateral de pantalla.
  static const double screenH = 20;
  /// Separación entre ítems de lista.
  static const double listGap = 12;
  /// Padding interno de tarjeta.
  static const double card = 16;
}

/// Radios de esquina.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius rSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius rMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius rLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius rXl = BorderRadius.all(Radius.circular(xl));
}

/// Tamaños y objetivos táctiles.
abstract final class AppSize {
  static const double icon = 24;
  static const double iconNav = 28;
  static const double iconStroke = 2;
  /// Mínimo táctil obligatorio.
  static const double touchTarget = 48;
  static const double buttonHeight = 52;
  /// CTA principal de Home / Escanear.
  static const double buttonHeightLarge = 64;
  static const double navBarHeight = 76;
  static const double thumb = 96;
  /// Alturas del bottom sheet del visor 3D.
  static const double sheetCollapsed = 96;
  static const double sheetMediumFraction = 0.45;
  static const double sheetFullFraction = 0.88;
  /// Diámetro del marcador de punto seguro sobre el render.
  static const double pointMarker = 56;
  static const double pointMarkerSelected = 72;
}

/// Elevación: sombra suave y difusa. En oscuro se usa superficie más clara.
abstract final class AppElevation {
  static const List<BoxShadow> e1 = [
    BoxShadow(color: Color(0x1A101A1C), blurRadius: 3, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> e2 = [
    BoxShadow(color: Color(0x1F101A1C), blurRadius: 12, offset: Offset(0, 4)),
  ];
  static const List<BoxShadow> e3 = [
    BoxShadow(color: Color(0x24101A1C), blurRadius: 24, offset: Offset(0, 8)),
  ];
  static const List<BoxShadow> sheet = [
    BoxShadow(color: Color(0x40000000), blurRadius: 34, offset: Offset(0, -12)),
  ];
  /// Halo del punto seguro (pulsa 1,2 s solo en modo emergencia).
  static const List<BoxShadow> pointHalo = [
    BoxShadow(color: Color(0x14FFD400), blurRadius: 0, spreadRadius: 12),
  ];
}

/// Duraciones de animación.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration base = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration pulse = Duration(milliseconds: 1200);
  static const Curve curve = Curves.easeOutCubic;
}
